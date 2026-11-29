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
    cardHeight: 640

    property string query: ""
    property int current: 0
    // эти программы показываются нижним блоком; всё новое попадает в верхний
    readonly property var serviceIds: ["cmake-gui", "htop", "kvantummanager", "assistant", "qdbusviewer",
        "linguist", "designer", "qv4l2", "qvidcap", "uuctl", "vim"]
    readonly property var found: {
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

    readonly property var groups: {
        const list = query.trim() === ""
            ? [{ title: "Программы", items: found.filter(a => !serviceIds.includes(a.id)) },
               { title: "Служебные", items: found.filter(a => serviceIds.includes(a.id)) }]
            : [{ title: "", items: found }]
        return list.filter(g => g.items.length > 0)
    }
    readonly property var apps: groups.reduce((all, g) => all.concat(g.items), [])

    readonly property int cellHeight: 108
    readonly property int headerHeight: 30
    readonly property int columns: Math.max(1, Math.floor(grid.width / 120))
    readonly property real cellWidth: Math.floor(grid.width / columns)
    readonly property var placement: {
        const cells = [], headers = []
        let y = 0, row = 0
        for (const g of groups) {
            if (g.title !== "") {
                headers.push({ title: g.title, y: y, divider: headers.length > 0 })
                y += headerHeight
            }
            g.items.forEach((item, i) => cells.push({
                x: (i % columns) * cellWidth, y: y + Math.floor(i / columns) * cellHeight,
                row: row + Math.floor(i / columns), col: i % columns }))
            const rows = Math.ceil(g.items.length / columns)
            y += rows * cellHeight + 6
            row += rows
        }
        return { cells: cells, headers: headers, height: y }
    }

    function select(index) {
        current = index
        const cell = placement.cells[index]
        if (!cell) return
        const top = cell.y <= headerHeight ? 0 : cell.y
        if (top < grid.contentY) grid.contentY = Math.max(0, top)
        else if (cell.y + cellHeight > grid.contentY + grid.height) grid.contentY = cell.y + cellHeight - grid.height
    }

    function launch(entry) {
        if (!entry) return
        Modal.close()
        entry.execute()
    }

    function move(step) {
        if (apps.length === 0) return
        select(Math.max(0, Math.min(apps.length - 1, current + step)))
    }

    // вверх и вниз: ближайшая по столбцу ячейка соседней строки, в том числе через границу блоков
    function moveRow(direction) {
        const from = placement.cells[current]
        if (!from) return
        let best = -1
        placement.cells.forEach((cell, i) => {
            if (cell.row !== from.row + direction) return
            if (best < 0 || Math.abs(cell.col - from.col) < Math.abs(placement.cells[best].col - from.col)) best = i
        })
        if (best >= 0) select(best)
    }

    onKeyPressed: e => {
        if (e.key === Qt.Key_Down) { moveRow(1); e.accepted = true }
        else if (e.key === Qt.Key_Up) { moveRow(-1); e.accepted = true }
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { launch(apps[current]); e.accepted = true }
    }
    Connections {
        target: Demo
        function onQueryChanged() { input.text = Demo.query; root.query = Demo.query; root.current = 0 }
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
            onTextChanged: { root.query = text; root.current = 0; grid.contentY = 0 }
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

    Flickable {
        id: grid
        anchors { top: field.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 14; topMargin: 10 }
        clip: true
        contentWidth: width
        contentHeight: root.placement.height
        boundsBehavior: Flickable.StopAtBounds

        Repeater {
            model: root.placement.headers

            Item {
                id: header
                required property var modelData
                y: modelData.y
                width: grid.width
                height: root.headerHeight

                Rectangle {
                    visible: header.modelData.divider
                    anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 8; rightMargin: 8 }
                    height: 1
                    color: Theme.strong
                }
                Text {
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    text: header.modelData.title
                    color: Theme.muted
                    font { family: Theme.font; pixelSize: 12; weight: Font.DemiBold }
                }
            }
        }

        Repeater {
            model: root.apps

            Item {
                id: cell
                required property var modelData
                required property int index
                readonly property var place: root.placement.cells[index] ?? ({ x: 0, y: 0 })
                readonly property bool selected: root.current === index
                x: place.x
                y: place.y
                width: root.cellWidth
                height: root.cellHeight

                Rectangle {
                    visible: cell.selected
                    anchors { fill: parent; margins: 4 }
                    radius: 12
                    color: Theme.strong
                }
                Column {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 10 }
                    spacing: 10

                    IconImage {
                        anchors.horizontalCenter: parent.horizontalCenter
                        implicitSize: 52
                        asynchronous: true
                        source: Quickshell.iconPath(cell.modelData.icon, "application-x-executable")
                    }
                    Text {
                        width: parent.width
                        text: cell.modelData.name
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        color: cell.selected ? Theme.primary : Theme.text
                        font { family: Theme.font; pixelSize: 13; weight: Font.Medium }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: root.current = cell.index
                    onClicked: root.launch(cell.modelData)
                }
            }
        }
    }

    Text {
        anchors.centerIn: grid
        visible: root.apps.length === 0
        text: "Ничего не найдено"
        color: Theme.faint
        font { family: Theme.font; pixelSize: 14 }
    }
}
