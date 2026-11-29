import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    width: 2560
    height: 1440
    color: "#0b0e18"

    readonly property color accent: config.accent || "#a8c3e6"
    readonly property color accentStrong: config.accentStrong || "#306ec0"
    readonly property color textColor: "#f5f5f7"
    readonly property color mutedColor: "#b4ffffff"
    readonly property string fontFamily: "Open Sans"
    readonly property string iconFamily: "JetBrainsMono Nerd Font"
    readonly property bool isPrimary: config.preview == "true" || typeof primaryScreen === "undefined" || primaryScreen
    property string sessionName: ""
    property int sessionIndex: sessionModel.lastIndex
    property bool busy: false
    property string message: ""

    function login() {
        if (busy || password.text === "")
            return
        busy = true
        message = ""
        sddm.login(userName.text, password.text, sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            root.message = "Неверный пароль"
            password.text = ""
            password.forceActiveFocus()
            shake.restart()
        }
        function onLoginSucceeded() {
            root.message = ""
        }
    }

    Image {
        id: backdrop
        anchors.fill: parent
        source: "background.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    Image {
        id: blurred
        anchors.fill: parent
        source: "blurred.jpg"
        fillMode: Image.PreserveAspectCrop
        visible: false
    }

    Rectangle {
        anchors.fill: parent
        color: "#33060914"
    }

    component Glass: Item {
        id: glass
        property real radius: 28

        ShaderEffectSource {
            id: slice
            anchors.fill: parent
            sourceItem: blurred
            sourceRect: {
                glass.x; glass.y; glass.width; glass.height; root.width; root.height
                const origin = glass.mapToItem(root, 0, 0)
                return Qt.rect(origin.x, origin.y, glass.width, glass.height)
            }
            visible: false
            hideSource: false
        }
        Rectangle {
            id: shape
            anchors.fill: parent
            radius: glass.radius
            layer.enabled: true
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            source: slice
            maskEnabled: true
            maskSource: shape
        }
        Rectangle {
            anchors.fill: parent
            radius: glass.radius
            color: "#47121624"
            border.width: 1
            border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.35)
        }
        Rectangle {
            anchors { top: parent.top; horizontalCenter: parent.horizontalCenter; topMargin: 1 }
            width: parent.width - glass.radius * 2
            height: 1
            color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.7)
        }
    }

    component PillButton: Rectangle {
        id: pill
        property string label
        property string icon
        signal activated

        width: row.implicitWidth + 32
        height: 40
        radius: 20
        color: area.containsMouse || activeFocus ? "#30ffffff" : "#14ffffff"
        border.width: 1
        border.color: activeFocus ? root.accent : "#24ffffff"
        activeFocusOnTab: true
        Keys.onReturnPressed: pill.activated()
        Keys.onSpacePressed: pill.activated()

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8
            Text {
                visible: pill.icon !== ""
                text: pill.icon
                color: root.textColor
                font { family: root.iconFamily; pixelSize: 15 }
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                visible: pill.label !== ""
                text: pill.label
                color: root.textColor
                font { family: root.fontFamily; pixelSize: 13 }
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pill.activated()
        }
    }

    Item {
        anchors.fill: parent
        visible: root.isPrimary

        Column {
            id: clock
            anchors { horizontalCenter: parent.horizontalCenter; bottom: card.top; bottomMargin: 44 }
            spacing: 0
            property var now: new Date()

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clock.now = new Date()
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.now, "HH:mm")
                color: root.textColor
                font { family: root.fontFamily; pixelSize: 112; weight: Font.Light }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.locale("ru_RU").toString(clock.now, "dddd, d MMMM")
                color: root.mutedColor
                font { family: root.fontFamily; pixelSize: 20 }
            }
        }

        Glass {
            id: card
            width: 400
            height: 252
            x: Math.round((root.width - width) / 2)
            y: Math.round(root.height * 0.47)
            transform: Translate { id: offset }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: offset; property: "x"; to: -12; duration: 60 }
                NumberAnimation { target: offset; property: "x"; to: 10; duration: 80 }
                NumberAnimation { target: offset; property: "x"; to: -6; duration: 70 }
                NumberAnimation { target: offset; property: "x"; to: 0; duration: 60 }
            }

            Column {
                anchors { fill: parent; margins: 32 }
                spacing: 18

                TextInput {
                    id: userName
                    width: parent.width
                    horizontalAlignment: TextInput.AlignHCenter
                    text: userModel.lastUser
                    color: root.textColor
                    selectionColor: root.accentStrong
                    font { family: root.fontFamily; pixelSize: 24; weight: Font.DemiBold }
                    activeFocusOnTab: true
                    clip: true
                    onAccepted: password.forceActiveFocus()

                    Text {
                        anchors.centerIn: parent
                        visible: userName.text === ""
                        text: "Имя пользователя"
                        color: "#80ffffff"
                        font { family: root.fontFamily; pixelSize: 18 }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 52
                    radius: 26
                    color: "#40000000"
                    border.width: password.activeFocus ? 2 : 1
                    border.color: password.activeFocus ? root.accent : "#33ffffff"

                    TextInput {
                        id: password
                        anchors { left: parent.left; right: submit.left; verticalCenter: parent.verticalCenter; leftMargin: 22; rightMargin: 10 }
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        color: root.textColor
                        selectionColor: root.accentStrong
                        font { family: root.fontFamily; pixelSize: 16; letterSpacing: 2 }
                        activeFocusOnTab: true
                        enabled: !root.busy
                        clip: true
                        onAccepted: root.login()
                    }
                    Text {
                        anchors { left: password.left; verticalCenter: parent.verticalCenter }
                        visible: password.text === ""
                        text: "Пароль"
                        color: "#80ffffff"
                        font { family: root.fontFamily; pixelSize: 15 }
                    }
                    Rectangle {
                        id: submit
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 6 }
                        width: 40
                        height: 40
                        radius: 20
                        color: root.accentStrong
                        opacity: password.text === "" || root.busy ? 0.45 : 1
                        Text {
                            anchors.centerIn: parent
                            text: ""
                            color: "white"
                            font { family: root.iconFamily; pixelSize: 15 }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.login()
                        }
                    }
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: keyboard.capsLock ? "Включён Caps Lock" : root.busy ? "Вход…" : root.message
                    color: root.message !== "" && !keyboard.capsLock ? "#ff7a85" : "#f2cd7e"
                    font { family: root.fontFamily; pixelSize: 13 }
                    height: 20
                }
            }
        }

        Row {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 56 }
            spacing: 12

            PillButton {
                visible: keyboard.layouts.length > 1
                icon: ""
                label: visible ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
                onActivated: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
            }

            PillButton {
                icon: ""
                label: root.sessionName || "Сеанс"
                onActivated: root.sessionIndex = (root.sessionIndex + 1) % sessions.count
            }

            PillButton {
                visible: sddm.canReboot
                icon: ""
                label: "Перезагрузить"
                onActivated: sddm.reboot()
            }

            PillButton {
                visible: sddm.canPowerOff
                icon: ""
                label: "Выключить"
                onActivated: sddm.powerOff()
            }
        }
    }

    Item {
        visible: false
        Repeater {
            id: sessions
            model: sessionModel
            Item {
                required property string name
                required property int index

                Binding {
                    target: root
                    property: "sessionName"
                    value: name
                    when: index === root.sessionIndex
                    restoreMode: Binding.RestoreNone
                }
            }
        }
    }

    Component.onCompleted: (userName.text === "" ? userName : password).forceActiveFocus()
}
