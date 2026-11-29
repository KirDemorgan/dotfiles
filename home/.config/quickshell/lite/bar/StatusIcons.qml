import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs

// Значки состояния, как в строке меню macOS: одноцветные; цвет — только у настоящей проблемы
// (нет сети). Микрофон, экран и камера — цветные капсулы слева. Наведение — подсказка, что это и чьё.
// Клик по острову — пункт управления (обрабатывает Bar).
Row {
    id: root
    spacing: 12
    anchors.verticalCenter: parent?.verticalCenter

    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property var btDevices: (bt?.devices?.values ?? []).filter(d => d.connected)

    // приватность — список в Privacy.qml; здесь только точки и клик
    readonly property var micUsers: Privacy.mic.map(u => u.name)

    Tip { id: tip }

    component Glyph: Text {
        id: g
        property string tipText
        color: Qt.rgba(1, 1, 1, 0.86)
        font { family: Theme.barIconFont; pixelSize: Theme.barIconSize }
        anchors.verticalCenter: parent?.verticalCenter
        HoverHandler { onHoveredChanged: tip.request(hovered ? g : null, g.tipText) }
    }

    component Chip: Rectangle {
        property string icon
        property color ink: "#2b1700"
        width: 34
        height: 24
        radius: 12
        Text {
            anchors.centerIn: parent
            text: parent.icon
            color: parent.ink
            font { family: Theme.barIconFont; pixelSize: 16 }
        }
    }

    // капсулы приватности: оранжевая — микрофон используется, красная — выключен в системе,
    // фиолетовая — захват экрана, зелёная — камера; клик — список программ
    Item {
        id: privacy
        visible: Privacy.count > 0 || root.micMuted
        anchors.verticalCenter: parent.verticalCenter
        width: chips.implicitWidth
        height: 24
        Row {
            id: chips
            spacing: 4
            Chip {
                visible: Privacy.mic.length > 0 || root.micMuted
                color: root.micMuted ? "#ff5f57" : "#ff9f0a"
                ink: root.micMuted ? "#2d0503" : "#2b1700"
                icon: root.micMuted ? "\u{f036d}" : "\u{f036c}"
            }
            Chip { visible: Privacy.screen.length > 0; color: "#bf5af2"; ink: "#1f0730"; icon: "\u{f0379}" }
            Chip { visible: Privacy.camera.length > 0; color: "#30d158"; ink: "#04240c"; icon: "\u{f0567}" }
        }
        HoverHandler {
            id: privHover
            onHoveredChanged: tip.request(hovered ? privacy : null,
                [root.micMuted ? "Микрофон выключен в системе" : "",
                 Privacy.mic.length ? "Микрофон: " + Privacy.mic.map(u => u.name).join(", ") : "",
                 Privacy.screen.length ? "Экран: " + Privacy.screen.map(u => u.name).join(", ") : "",
                 Privacy.camera.length ? "Камера: " + Privacy.camera.map(u => u.name).join(", ") : ""].filter(s => s).join("\n"))
        }
        MouseArea {
            anchors { fill: parent; margins: -4 }
            enabled: Privacy.count > 0
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const p = privacy.mapToItem(null, privacy.width / 2, 0)
                Modal.toggleAt("privacy", p.x + 10, QsWindow.window?.screen ?? null)
            }
        }
    }

    Glyph {
        visible: Session.idleInhibit
        text: ""
        tipText: "Экран не гаснет"
    }
    Glyph {
        text: Net.wired ? "\u{f0200}" : Net.wifi ? "" : ""
        color: Net.wired || Net.wifi ? Qt.rgba(1, 1, 1, 0.86) : Theme.danger
        tipText: Net.wired ? "Сеть: " + Net.wired.name : Net.wifi ? "Wi-Fi: " + Net.wifi.name : "Нет подключения"
    }
    Glyph {
        visible: Net.vpns.length > 0
        text: "\u{f099d}"
        tipText: "VPN: " + Net.vpns.map(v => v.name).join(", ")
    }
    Glyph {
        visible: root.btDevices.length > 0
        text: ""
        tipText: "Bluetooth: " + root.btDevices.map(d => d.name + (d.batteryAvailable ? " · " + Math.round(d.battery * 100) + "%" : "")).join("\n")
    }
    Volume {
        id: vol
        HoverHandler {
            onHoveredChanged: tip.request(hovered ? vol : null,
                "Звук: " + (Pipewire.defaultAudioSink?.description || "—") + "\nколесо — громкость, СКМ — без звука")
        }
    }
}
