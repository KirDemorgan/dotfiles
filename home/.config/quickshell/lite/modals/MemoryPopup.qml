pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs

// «Память»: сколько занято, график за 2 минуты, кэш и swap, самые прожорливые программы
ModalWindow {
    id: root
    name: "memory"
    dropdown: true
    cardWidth: 440
    cardHeight: col.implicitHeight + 32

    property var apps: []
    readonly property real used: SysInfo.memUsed
    readonly property real total: SysInfo.memTotal
    readonly property real free: SysInfo.memFree
    readonly property real cache: Math.max(0, total - used - free)

    function gib(value) { return value.toFixed(1) + " ГиБ" }
    function size(kb) { return kb >= 1048576 ? (kb / 1048576).toFixed(1) + " ГиБ" : Math.round(kb / 1024) + " МиБ" }

    Process {
        id: top
        command: [Quickshell.env("HOME") + "/.local/bin/mem-top", "7"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.apps = JSON.parse(text) } catch (e) {}
            }
        }
    }
    Timer { interval: 3000; running: true; repeat: true; triggeredOnStart: true; onTriggered: top.running = true }

    component Module: Glass {
        radius: 12
        color: Qt.rgba(0, 0, 0, 0.22)
        sheen: false
        interactive: false
        fresnel: 0.5
        rimColor: Qt.rgba(1, 1, 1, 0.07)
        glintColor: Qt.rgba(1, 1, 1, 0.55)
        rimWidth: 1
    }

    component Legend: Row {
        id: legend
        property color swatch
        property string title
        property string value
        spacing: 6
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 8; height: 8; radius: 4; color: legend.swatch }
        Text { text: legend.title; color: Theme.muted; font { family: Theme.font; pixelSize: 11 } }
        Text { text: legend.value; color: Theme.text; font { family: Theme.font; pixelSize: 11; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
    }

    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        spacing: 10

        Item {
            width: col.width
            height: 22
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Память"
                color: Theme.text
                font { family: Theme.font; pixelSize: 16; weight: Font.DemiBold }
            }
            Text {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: root.used.toFixed(1) + " / " + root.gib(root.total)
                color: Theme.muted
                font { family: Theme.font; pixelSize: 12; features: ({ "tnum": 1 }) }
            }
        }

        Module {
            width: col.width
            height: usage.implicitHeight + 24

            Column {
                id: usage
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                spacing: 10

                Item {
                    width: parent.width
                    height: 36
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Text { text: "Занято"; color: Theme.text; font { family: Theme.font; pixelSize: 14; weight: Font.DemiBold } }
                        Text {
                            text: "доступно " + root.gib(root.total - root.used)
                            color: Theme.muted
                            font { family: Theme.font; pixelSize: 12; features: ({ "tnum": 1 }) }
                        }
                    }
                    Text {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: SysInfo.mem + "%"
                        color: SysInfo.mem >= 90 ? Theme.danger : SysInfo.mem >= 75 ? Theme.warning : Theme.text
                        font { family: Theme.font; pixelSize: 30; weight: Font.DemiBold; features: ({ "tnum": 1 }) }
                    }
                }

                Canvas {
                    id: graph
                    width: parent.width
                    height: 70
                    readonly property var history: SysInfo.memHistory
                    onHistoryChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        ctx.lineWidth = 1
                        ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.07)
                        for (const level of [0.25, 0.5, 0.75]) {
                            const y = Math.round(height - level * height) + 0.5
                            ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke()
                        }
                        const points = history
                        if (points.length < 2) return
                        const step = width / (SysInfo.historyLength - 1)
                        const start = width - (points.length - 1) * step
                        const yOf = value => height - 2 - value / 100 * (height - 6)
                        const trace = () => points.forEach((v, i) => i === 0 ? ctx.moveTo(start, yOf(v)) : ctx.lineTo(start + i * step, yOf(v)))
                        ctx.beginPath(); trace(); ctx.lineTo(width, height); ctx.lineTo(start, height); ctx.closePath()
                        const fill = ctx.createLinearGradient(0, 0, 0, height)
                        fill.addColorStop(0, Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.45))
                        fill.addColorStop(1, Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.03))
                        ctx.fillStyle = fill
                        ctx.fill()
                        ctx.beginPath(); trace()
                        ctx.lineJoin = "round"
                        ctx.strokeStyle = Theme.primary
                        ctx.lineWidth = 2
                        ctx.stroke()
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 8
                    radius: 4
                    color: Qt.rgba(1, 1, 1, 0.10)
                    Rectangle {
                        width: root.total > 0 ? Math.min(parent.width, parent.width * (root.used + root.cache) / root.total) : 0
                        height: parent.height
                        radius: 4
                        color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.35)
                    }
                    Rectangle {
                        width: root.total > 0 ? parent.width * root.used / root.total : 0
                        height: parent.height
                        radius: 4
                        color: Theme.accent
                    }
                }

                Flow {
                    width: parent.width
                    spacing: 14
                    Legend { swatch: Theme.accent; title: "занято"; value: root.gib(root.used) }
                    Legend { swatch: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.5); title: "кэш, освободится"; value: root.gib(root.cache) }
                    Legend { swatch: Qt.rgba(1, 1, 1, 0.25); title: "свободно"; value: root.gib(root.free) }
                    Legend { swatch: SysInfo.swapUsed > 0.5 ? Theme.warning : Theme.faint; title: "swap"; value: SysInfo.swapUsed.toFixed(1) + " / " + root.gib(SysInfo.swapTotal) }
                }
            }
        }

        Module {
            width: col.width
            height: list.implicitHeight + 24

            Column {
                id: list
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                spacing: 9

                Text {
                    text: "Кто занимает память"
                    color: Theme.text
                    font { family: Theme.font; pixelSize: 13; weight: Font.DemiBold }
                }
                Text {
                    visible: root.apps.length === 0
                    text: "считаю…"
                    color: Theme.faint
                    font { family: Theme.font; pixelSize: 12 }
                }
                Repeater {
                    model: root.apps

                    Item {
                        id: appRow
                        required property var modelData
                        width: list.width
                        height: 24

                        Text {
                            anchors { left: parent.left; top: parent.top; right: amount.left; rightMargin: 8 }
                            text: appRow.modelData.name + (appRow.modelData.count > 1 ? "  ×" + appRow.modelData.count : "")
                            elide: Text.ElideRight
                            color: Theme.text
                            font { family: Theme.font; pixelSize: 12 }
                        }
                        Text {
                            id: amount
                            anchors { right: parent.right; top: parent.top }
                            text: root.size(appRow.modelData.kb)
                            color: Theme.muted
                            font { family: Theme.font; pixelSize: 12; features: ({ "tnum": 1 }) }
                        }
                        Rectangle {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: 4
                            radius: 2
                            color: Qt.rgba(1, 1, 1, 0.08)
                            Rectangle {
                                width: parent.width * appRow.modelData.kb / Math.max(1, root.apps[0]?.kb ?? 1)
                                height: parent.height
                                radius: 2
                                color: Theme.accent
                            }
                        }
                    }
                }
            }
        }
    }
}
