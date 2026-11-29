pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs

// Лаунчер: DesktopEntries (без парсинга .desktop руками), стрелки — выбор в сетке, Enter — запуск
ModalWindow {
    id: root
    name: "launcher"
    cardWidth: 760
    cardHeight: 560

    property string query: ""
    readonly property var apps: {
        const q = query.trim().toLowerCase()
        const all = DesktopEntries.applications.values.filter(a => !a.noDisplay)
        if (q === "")
            return all.slice().sort((a, b) => a.name.localeCompare(b.name))
        const scored = []
        for (const a of all) {
            const name = a.name.toLowerCase()
            let s = name.startsWith(q) ? 0
                : name.split(/\s+/).some(w => w.startsWith(q)) ? 1
                : name.includes(q) ? 2
                : (a.genericName ?? "").toLowerCase().includes(q) ? 3
                : a.keywords.some(k => k.toLowerCase().includes(q)) ? 4
                // по имени программы: «wdisplays» найдёт «Displays»
                : (a.id ?? "").toLowerCase().includes(q) || (a.execString ?? "").toLowerCase().includes(q) ? 5
                : (a.comment ?? "").toLowerCase().includes(q) ? 6
                : -1
            if (s >= 0) scored.push([s, a])
        }
        return scored.sort((x, y) => x[0] - y[0] || x[1].name.localeCompare(y[1].name)).map(x => x[1])
    }

    function launch(entry) {
        if (!entry) return
        Modal.close()
        entry.execute()
    }

    function move(step) {
        if (grid.count === 0) return
        grid.currentIndex = Math.max(0, Math.min(grid.count - 1, grid.currentIndex + step))
    }

    onKeyPressed: e => {
        if (e.key === Qt.Key_Down) { move(grid.columns); e.accepted = true }
        else if (e.key === Qt.Key_Up) { move(-grid.columns); e.accepted = true }
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { launch(apps[grid.currentIndex]); e.accepted = true }
    }
    Connections {
        target: Demo
        function onQueryChanged() { input.text = Demo.query; root.query = Demo.query; grid.currentIndex = 0 }
    }

    // поиск
    Rectangle {
        id: field
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 14 }
        height: 46
        radius: 14
        color: Theme.weak
        border { width: 1; color: input.activeFocus ? Theme.primary : Theme.strong }

        Text {
            id: glass
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            text: ""
            color: Theme.muted
            font { family: Theme.iconFont; pixelSize: 16 }
        }
        TextInput {
            id: input
            anchors { left: glass.right; leftMargin: 12; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            focus: true
            color: Theme.text
            selectionColor: Theme.primary
            font { family: Theme.font; pixelSize: 16 }
            onTextChanged: { root.query = text; grid.currentIndex = 0 }
            // стрелки влево и вправо ходят по сетке, а не по тексту запроса
            Keys.onLeftPressed: root.move(-1)
            Keys.onRightPressed: root.move(1)

            Text {
                visible: !input.text
                text: "Приложения…"
                color: Theme.faint
                font: input.font
            }
        }
    }

    GridView {
        id: grid
        readonly property int columns: Math.max(1, Math.floor(width / 120))
        anchors { top: field.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 14; topMargin: 10 }
        clip: true
        model: root.apps
        cellWidth: Math.floor(width / columns)
        cellHeight: 116
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        highlight: Item {
            Rectangle { anchors.fill: parent; anchors.margins: 4; radius: 12; color: Theme.strong }
        }

        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth
            height: grid.cellHeight

            Column {
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 10 }
                spacing: 10

                IconImage {
                    anchors.horizontalCenter: parent.horizontalCenter
                    implicitSize: 56
                    asynchronous: true
                    source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable")
                }
                Text {
                    width: parent.width
                    text: cell.modelData.name
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    color: cell.GridView.isCurrentItem ? Theme.primary : Theme.text
                    font { family: Theme.font; pixelSize: 13; weight: Font.Medium }
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: grid.currentIndex = cell.index
                onClicked: root.launch(cell.modelData)
            }
        }

        Text {
            anchors.centerIn: parent
            visible: grid.count === 0
            text: "Ничего не найдено"
            color: Theme.faint
            font { family: Theme.font; pixelSize: 14 }
        }
    }
}
