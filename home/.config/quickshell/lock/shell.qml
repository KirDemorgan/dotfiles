//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Services.Mpris

// Экран блокировки в стиле оболочки lite: размытые обои монитора, крупные часы, стеклянное поле пароля.
// Отдельный процесс (qs -c lock): блокирует при запуске, после верного пароля снимает блокировку и выходит.
// Если процесс упадёт, сессия останется заблокированной — lock-скрипт тогда запускает hyprlock.
ShellRoot {
    id: root

    property string password: ""
    property bool busy: false            // PAM проверяет
    property bool failed: false
    property int fails: 0
    property var walls: ({})             // выход → путь к обоям (awww)
    property string layout: ""

    function submit() {
        if (busy || password === "") return
        busy = true
        failed = false
        pam.start()
    }
    function type(e) {
        if (busy) { e.accepted = true; return }
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) submit()
        else if (e.key === Qt.Key_Escape) password = ""
        else if (e.key === Qt.Key_Backspace) password = (e.modifiers & Qt.ControlModifier) ? "" : password.slice(0, -1)
        else if (e.text && e.text.length === 1 && e.text >= " ") { password += e.text; failed = false }
        else return
        e.accepted = true
    }

    PamContext {
        id: pam
        config: "hyprlock"
        onPamMessage: if (responseRequired) respond(root.password)
        onCompleted: result => {
            root.busy = false
            if (result === PamResult.Success) {
                lock.locked = false
                Qt.quit()
            } else {
                root.password = ""
                root.failed = true
                root.fails++
            }
        }
        onError: { root.busy = false; root.failed = true; root.password = "" }
    }

    // обои каждого монитора и раскладка — для фона и подписи
    Process {
        running: true
        command: ["awww", "query"]
        stdout: SplitParser {
            onRead: line => {
                const m = /: ([^:]+): .*image: (.+)$/.exec(line)
                if (m) { const w = Object.assign({}, root.walls); w[m[1]] = m[2]; root.walls = w }
            }
        }
    }
    Process {
        running: true
        command: ["mmsg", "watch", "keyboardlayout"]
        stdout: SplitParser { onRead: line => { try { root.layout = JSON.parse(line).layout } catch (e) {} } }
    }

    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? null

    // оформление — общее для блокировки и предпросмотра
    component Face: Rectangle {
        id: surface
        required property string screenName
        readonly property bool main: screenName === "DP-3" || Quickshell.screens.length === 1
        color: "#0a0a0c"


        // фон: обои монитора, размытые и приглушённые
        Image {
            id: wall
            anchors.fill: parent
            source: root.walls[surface.screenName] ? "file://" + root.walls[surface.screenName] : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize { width: surface.width / 4; height: surface.height / 4 }   // мельче — сильнее размытие
            asynchronous: true
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            source: wall
            visible: wall.status === Image.Ready
            blurEnabled: true
            blur: 1
            blurMax: 64
            saturation: -0.2
            brightness: -0.3
            opacity: 0
            Component.onCompleted: opacity = 1
            Behavior on opacity { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.15) }
                GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.45) }
            }
        }

        // клавиатура — с любого монитора (фокус может достаться любому)
        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: e => root.type(e)
        }

        // часы и дата
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * (surface.main ? 0.2 : 0.38) }
            spacing: 4
            opacity: surface.main ? 1 : 0.7
            Text {
                id: clock
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(now.date, "HH:mm")
                color: Theme.text
                font { family: Theme.font; pixelSize: surface.main ? 148 : 96; weight: Font.Medium; features: ({ "tnum": 1 }) }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: now.date.toLocaleDateString(Qt.locale("ru_RU"), "dddd, d MMMM")
                color: Qt.rgba(1, 1, 1, 0.66)
                font { family: Theme.font; pixelSize: surface.main ? 22 : 16 }
            }
        }

        // поле пароля
        Item {
            id: field
            visible: surface.main
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.24 }
            width: 340
            height: 52
            property real shake: 0
            Connections {
                target: root
                function onFailsChanged() { shakeAnim.restart() }
            }
            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: field; property: "shake"; to: -10; duration: 50 }
                NumberAnimation { target: field; property: "shake"; to: 8; duration: 70 }
                NumberAnimation { target: field; property: "shake"; to: -5; duration: 70 }
                NumberAnimation { target: field; property: "shake"; to: 0; duration: 90; easing.type: Easing.OutCubic }
            }
            transform: Translate { x: field.shake }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Qt.rgba(0.05, 0.05, 0.07, 0.55)
                border {
                    width: 1
                    color: root.failed ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.8)
                         : root.password ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.6) : Qt.rgba(1, 1, 1, 0.14)
                }
                Behavior on border.color { ColorAnimation { duration: 180 } }
            }
            Text {
                anchors.centerIn: parent
                visible: root.password === ""
                text: root.busy ? "Проверка…" : root.failed ? "Неверный пароль" : "Пароль"
                color: root.failed ? Theme.danger : Qt.rgba(1, 1, 1, 0.4)
                font { family: Theme.font; pixelSize: 15 }
            }
            // точки — по одной на символ, появляются с лёгким ростом
            Row {
                anchors.centerIn: parent
                spacing: 8
                Repeater {
                    model: Math.min(root.password.length, 24)
                    Rectangle {
                        width: 8; height: 8; radius: 4
                        color: Theme.text
                        opacity: root.busy ? 0.5 : 1
                        scale: 0.4
                        Component.onCompleted: scale = 1
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    }
                }
            }
            Text {
                anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                text: root.layout.toLowerCase().startsWith("russian") ? "RU" : root.layout ? "EN" : ""
                color: Qt.rgba(1, 1, 1, 0.4)
                font { family: Theme.font; pixelSize: 11; weight: Font.DemiBold; letterSpacing: 1 }
            }
        }

        // сейчас играет
        Text {
            visible: surface.main && root.player !== null
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 56 }
            width: Math.min(implicitWidth, parent.width * 0.6)
            elide: Text.ElideRight
            text: root.player ? (root.player.trackArtist ? root.player.trackArtist + " — " : "") + root.player.trackTitle : ""
            color: Qt.rgba(1, 1, 1, 0.5)
            font { family: Theme.font; pixelSize: 14 }
        }
    }

    WlSessionLock {
        id: lock
        locked: !root.preview

        WlSessionLockSurface {
            id: lockSurface
            Face { anchors.fill: parent; screenName: lockSurface.screen?.name ?? "" }
        }
    }

    // предпросмотр (QS_LOCK_PREVIEW=1): без блокировки и без клавиатуры, клики насквозь, сам закрывается
    readonly property bool preview: Quickshell.env("QS_LOCK_PREVIEW") === "1"
    Variants {
        model: root.preview ? Quickshell.screens : []
        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}
            color: "transparent"
            Face { anchors.fill: parent; screenName: modelData.name }
        }
    }
    Timer { running: root.preview; interval: 6000; onTriggered: Qt.quit() }

    SystemClock { id: now; precision: SystemClock.Minutes }
}
