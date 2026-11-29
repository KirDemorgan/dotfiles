import QtQuick
import Quickshell
import qs

// Сеть в баре: только показывает состояние
Item {
    id: root
    readonly property bool online: !!(Net.wired || Net.wifi)
    implicitWidth: ic.implicitWidth
    implicitHeight: 20
    anchors.verticalCenter: parent?.verticalCenter

    Text {
        id: ic
        anchors.centerIn: parent
        text: Net.wired ? "\u{f0200}" : Net.wifi ? "\uf1eb" : "\uf127"
        color: root.online ? Theme.text : Theme.danger
        font { family: Theme.barIconFont; pixelSize: Theme.barIconSize }
    }
    Tip { id: tip }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -6
        hoverEnabled: true
        onContainsMouseChanged: tip.request(containsMouse ? root : null,
            (root.online ? (Net.wired ? "Проводная сеть" : "Wi-Fi") : "Нет сети")
            + (Net.vpns.length ? " · туннель: " + Net.vpns.map(v => v.name).join(", ") : ""))
    }
}
