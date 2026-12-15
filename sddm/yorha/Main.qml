import QtQuick 2.15

Rectangle {
    id: root
    color: "#cdc8b0"

    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property color dark: "#2a2822"
    readonly property color ink: "#4a4639"
    readonly property color muted: "#8a846e"
    readonly property color light: "#cdc8b0"
    readonly property color red: "#e84a3f"
    property string user: userModel.lastUser
    property date now: new Date()
    property bool failed: false

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true
            pass.text = ""
            pass.forceActiveFocus()
        }
    }

    component YButton: Rectangle {
        property string label: ""
        signal clicked()
        width: 380; height: 40
        color: area.containsMouse ? root.ink : root.dark
        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 14
            text: "◆  " + parent.label
            color: root.light
            font.family: root.mono
            font.pixelSize: 14
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: parent.clicked()
        }
    }

    // Barra superior
    Rectangle {
        anchors.top: parent.top
        width: parent.width; height: 36
        color: root.dark
        Text {
            x: 20; anchors.verticalCenter: parent.verticalCenter
            text: "◈ LOGIN"
            color: root.light
            font.family: root.mono; font.pixelSize: 13; font.letterSpacing: 2
        }
    }

    // Barra inferior
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width; height: 36
        color: root.dark
        Text {
            x: 20; anchors.verticalCenter: parent.verticalCenter
            text: root.failed ? "Authentication failed. Retry." : "Enter credentials to proceed."
            color: root.failed ? root.red : root.light
            font.family: root.mono; font.pixelSize: 13
        }
    }

    // Izquierda: usuario
    Column {
        x: 60; y: 90
        spacing: 14
        Text {
            text: "LOGIN"
            color: root.ink
            font.family: root.mono; font.pixelSize: 44; font.bold: true
        }
        Rectangle {
            width: 300; height: 44
            color: root.dark
            Text {
                x: 14; anchors.verticalCenter: parent.verticalCenter
                text: "◈  " + root.user.toUpperCase()
                color: root.light
                font.family: root.mono; font.pixelSize: 15
            }
        }
    }

    // Centro: reloj y título
    Column {
        anchors.centerIn: parent
        spacing: 10
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "hh:mm")
            color: root.ink
            font.family: root.mono; font.pixelSize: 96
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "yyyy.MM.dd")
            color: root.muted
            font.family: root.mono; font.pixelSize: 18; font.letterSpacing: 3
        }
        Item { width: 1; height: 16 }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "[ NieR:Automata ]"
            color: root.ink
            font.family: root.mono; font.pixelSize: 30; font.letterSpacing: 4
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "YoRHa Operating System"
            color: root.muted
            font.family: root.mono; font.pixelSize: 12
        }
    }

    // Derecha: autenticación y botones
    Column {
        anchors.right: parent.right
        anchors.rightMargin: 60
        y: 90
        spacing: 12

        Rectangle {
            width: 380; height: 30
            color: root.dark
            Text {
                x: 14; anchors.verticalCenter: parent.verticalCenter
                text: "Authentication"
                color: root.light
                font.family: root.mono; font.pixelSize: 13; font.bold: true
            }
        }

        Rectangle {
            width: 380; height: 46
            color: root.dark
            border.width: 2
            border.color: root.failed ? root.red : root.dark

            Text {
                x: 14; anchors.verticalCenter: parent.verticalCenter
                visible: pass.text === ""
                text: "ENTER CREDENTIALS"
                color: root.muted
                font.family: root.mono; font.pixelSize: 13
            }
            TextInput {
                id: pass
                anchors.fill: parent
                anchors.margins: 14
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "■"
                color: root.light
                font.family: root.mono; font.pixelSize: 16
                focus: true
                onAccepted: sddm.login(root.user, text, sessionModel.lastIndex)
                onTextChanged: root.failed = false
            }
        }

        YButton { label: "Power Off"; onClicked: sddm.powerOff() }
        YButton { label: "Reboot"; onClicked: sddm.reboot() }

        Rectangle {
            width: 380; height: 40
            color: root.dark
            Text {
                x: 14; anchors.verticalCenter: parent.verticalCenter
                text: "◆  Session: Hyprland"
                color: root.light
                font.family: root.mono; font.pixelSize: 14
            }
        }
    }

    Component.onCompleted: pass.forceActiveFocus()
}
