import QtQuick
import Ambrosia

// Kerberos SSO Embedded Login form (KerberosMacLoginViewControllerEmbedded-view-230x125, 230x125pt).
// Measured against macOS 27.3 Golden Gate AppSSOKerberos KerberosMacLoginViewControllerEmbedded in Dark and Light modes.
Item {
    id: root
    implicitWidth: 230
    implicitHeight: 125
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string username: ""
    property string password: ""
    property int optionIndex: 0
    readonly property var optionItems: ["Options", "Use a SmartCard or identity", "Sign in automatically"]

    signal switchSmartCardRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderColor: dark ? "#a8a8a8" : "#808080"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Username field (4, -1, 222x24 -> bottom border y=22)
    Rectangle {
        x: 4
        y: -1
        width: 222
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Username"
            visible: userInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
        }

        TextInput {
            id: userInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.username
            onTextChanged: root.username = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
            clip: true
        }
    }

    // Password field (4, 29, 222x24 -> borders y=29..52)
    Rectangle {
        x: 4
        y: 29
        width: 222
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Password"
            visible: passInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
        }

        TextInput {
            id: passInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
            clip: true
        }
    }

    // Options capsule pulldown (63.5, 60, 103x28, r=14)
    Rectangle {
        x: 63.5
        y: 60
        width: 103
        height: 28
        radius: 14
        color: root.btnFill

        Text {
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.optionItems[root.optionIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
            elide: Text.ElideRight
            width: parent.width - 34
        }

        Canvas {
            id: optChev
            x: parent.width - 20
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 8
            property color strokeColor: root.btnText
            onStrokeColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = strokeColor;
                ctx.lineWidth = 1.5;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(1.5, 2.0);
                ctx.lineTo(5.0, 5.8);
                ctx.lineTo(8.5, 2.0);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.optionIndex = (root.optionIndex + 1) % root.optionItems.length
        }
    }

    // Switch SmartCard capsule button (5, 96, 220x28, r=14)
    Rectangle {
        x: 5
        y: 96
        width: 220
        height: 28
        radius: 14
        color: scMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Switch SmartCard"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: scMa
            anchors.fill: parent
            onClicked: root.switchSmartCardRequested()
        }
    }
}
