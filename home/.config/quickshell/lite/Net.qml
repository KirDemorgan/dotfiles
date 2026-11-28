pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Состояние сети только для чтения (`ip`): NetworkManager не нужен, настройки сети не меняются
Singleton {
    id: root
    property var active: []      // [{ name, type, device }]
    readonly property var vpns: active.filter(c => c.type === "tun")
    readonly property var wired: active.find(c => c.type === "802-3-ethernet")
    readonly property var wifi: active.find(c => c.type === "802-11-wireless")

    Process {
        id: poll
        command: ["ip", "-j", "link", "show", "up"]
        stdout: StdioCollector {
            onStreamFinished: {
                let links = []
                try { links = JSON.parse(text) } catch (e) { return }
                root.active = links.filter(l => (l.flags ?? []).includes("LOWER_UP") && l.link_type !== "loopback").map(l => ({
                    name: l.ifname, device: l.ifname,
                    type: l.link_type !== "ether" ? "tun" : l.ifname.startsWith("wl") ? "802-11-wireless"
                          : l.ifname.startsWith("en") || l.ifname.startsWith("eth") ? "802-3-ethernet" : "other"
                }))
            }
        }
    }
    function refresh(): void { poll.running = true }
    Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: poll.running = true }
}
