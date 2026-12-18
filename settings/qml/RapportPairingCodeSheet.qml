// RapportPairingCodeSheet.qml — 6-digit device authentication pairing code sheet
// Reference: macOS 26 RapportUI_RPPairingUI_macOS_RPPairingWindowController-win-440x168 (440x172)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 440
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight
    focus: true

    property string promptText: "Enter the authentication code shown on the other device"
    property string code: ""

    signal cancelled()
    signal verified(string code)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color buttonBg: dark ? "#303030" : "#e3e3e3"
    readonly property color buttonText: dark ? "#dfdfdf" : "#232323"
    readonly property color disabledButtonBg: dark ? "#262626" : "#ececec"
    readonly property color disabledButtonText: dark ? "#5c5c5c" : "#afafaf"
    readonly property bool canVerify: code.length === 6

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Backspace && root.code.length > 0) {
            root.code = root.code.slice(0, -1)
            event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            root.cancelled()
            event.accepted = true
        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && root.canVerify) {
            root.verified(root.code)
            event.accepted = true
        } else if (event.text >= "0" && event.text <= "9" && root.code.length < 6) {
            root.code += event.text
            event.accepted = true
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
    }

    Repeater {
        model: [120, 156, 192, 236, 272, 308]

        Item {
            required property int index
            required property real modelData
            x: modelData
            y: 66
            width: 10
            height: 28

            Rectangle {
                visible: index >= root.code.length
                x: 0
                y: 13
                width: 10
                height: 2.5
                color: root.textColor
            }

            Text {
                visible: index < root.code.length
                anchors.centerIn: parent
                text: index < root.code.length ? root.code.charAt(index) : ""
                font.family: Theme.uiFont
                font.pixelSize: 22
                font.weight: Font.Medium
                color: root.textColor
            }
        }
    }

    // Cancel button
    Rectangle {
        x: 282.5
        y: 128
        width: 66
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Verify button
    Rectangle {
        x: 360.5
        y: 128
        width: 59.5
        height: 24
        radius: 6
        color: root.canVerify ? root.buttonBg : root.disabledButtonBg

        Text {
            anchors.centerIn: parent
            text: "Verify"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canVerify ? root.buttonText : root.disabledButtonText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.canVerify
            onClicked: root.verified(root.code)
        }
    }
}
