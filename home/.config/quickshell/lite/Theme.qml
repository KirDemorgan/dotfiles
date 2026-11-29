pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// «Жидкое стекло»: подложки полупрозрачные, размытие под ними делает mango
// (blur_layer=1 — размывается только то, что под непрозрачными пикселями).
// Тексты — белый с разной прозрачностью, как vibrancy в macOS.
Singleton {
    // стекло
    readonly property color glass: Qt.rgba(0.07, 0.07, 0.10, Session.blurOff ? 0.93 : 0.16)       // бар, всплывашки (без блюра — плотнее)
    readonly property color glassStrong: Qt.rgba(0.06, 0.06, 0.09, Session.blurOff ? 0.95 : 0.20) // окна
    // кромка и блики — в цвет акцента (следуют за обоями вместе с primary)
    readonly property color rim: Qt.rgba(primary.r, primary.g, primary.b, 0.30)       // кромка стекла
    readonly property color rimSoft: Qt.rgba(1, 1, 1, 0.07)   // волосяная граница модулей внутри стекла (нейтральная: акцент — только у кромки стекла)
    readonly property color glint: Qt.rgba(primary.r, primary.g, primary.b, 0.70)     // «линза» по верхнему краю
    readonly property color sheen: Qt.rgba(primary.r, primary.g, primary.b, 0.10)     // верхний блик

    // заливки поверх стекла
    readonly property color base: "#000000"                       // текст на светлых/цветных плашках
    readonly property color weak: Qt.rgba(1, 1, 1, 0.05)
    readonly property color strong: Qt.rgba(1, 1, 1, 0.10)
    readonly property color border: Qt.rgba(1, 1, 1, 0.18)
    readonly property color selected: Qt.rgba(1, 1, 1, 0.88)      // «линза» активного элемента
    readonly property color dim: "transparent"

    readonly property color text: "#f5f5f7"
    readonly property color muted: Qt.rgba(1, 1, 1, 0.62)
    readonly property color faint: Qt.rgba(1, 1, 1, 0.36)
    // акцент берётся с обоев: wall-accent пишет ~/.cache/qs-lite/accent.json (его зовёт wallpick),
    // файл отслеживается — смена обоев перекрашивает всё сразу, с плавным переходом
    property color primary: wall.primary                          // светлый: значки, текст
    property color accent: wall.accent                            // насыщенный: включённые переключатели
    Behavior on primary { ColorAnimation { duration: 400 } }
    Behavior on accent { ColorAnimation { duration: 400 } }
    // при старте — пересчитать по тому, что сейчас на обоях (их могли сменить не через wallpick)
    Component.onCompleted: Quickshell.execDetached(["@HOME@/.local/bin/wall-accent"])

    FileView {
        path: Quickshell.env("HOME") + "/.cache/qs-lite/accent.json"
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        JsonAdapter {
            id: wall
            property string primary: "#a6c8ff"
            property string accent: "#0a84ff"
        }
    }
    readonly property color danger: "#ff6961"
    readonly property color success: "#30d158"
    readonly property color warning: "#ffd60a"

    readonly property string font: "Open Sans"
    readonly property string iconFont: "JetBrainsMono Nerd Font Mono"
    readonly property int fontSize: 14
    // значки бара: в варианте Propo они не сжаты до ширины одной буквы
    readonly property string barIconFont: "JetBrainsMono Nerd Font Propo"
    readonly property int barIconSize: 18
    // движение: три длительности и один характер (замедление в конце, без отскоков).
    // Уход всегда быстрее появления — интерфейс не должен заставлять ждать.
    readonly property int dFast: 120     // наведение, цвет, нажатие
    readonly property int dBase: 200     // появление, смена состояния, размеры
    readonly property int dSlow: 320     // крупные перемещения
    readonly property int dExit: 140     // исчезновение
    readonly property int radius: 18
    readonly property int barHeight: 36

    // склонение по числу: plural(1, "окно", "окна", "окон") → «окно»
    function plural(n, one, few, many) {
        const a = Math.abs(n) % 100, b = a % 10
        return a > 10 && a < 20 ? many : b === 1 ? one : b >= 2 && b <= 4 ? few : many
    }

    // основной монитор (бар, уведомления, отсчёт, демо): меняется здесь, одной строкой
    readonly property string primaryMonitor: "DP-3"
    function primaryScreen() { return Quickshell.screens.find(s => s.name === primaryMonitor) ?? Quickshell.screens[0] }
}
