// RapportAuthCodeSheet.qml — macOS 27.3 Rapport 6-Digit Device Authentication Code prompt
// Storyboard: RapportUI.framework/RPPairingUI_macOS.storyboardc:RPPairingWindowController (440x172)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 440
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string prompt: "Enter the authentication code shown on the other device"
    property string pinCode: ""

    signal cancelClicked()
    signal verifyClicked()

    readonly property bool canVerify: !root.matchNib && root.pinCode.length === 6
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color disabledTextColor: dark ? "#616161" : "#b6b6b6"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color btnDisabledFill: dark ? "#2d2b2b" : "#f5f5f5"

    color: bgColor

    Text {
        x: 18; y: 20; width: 404
        horizontalAlignment: Text.AlignHCenter
        text: root.prompt
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    // 6-digit PIN entry display (3 + 3 grouped)
    Repeater {
        model: [107.5, 143.5, 179.5, 223.5, 259.5, 295.5]
        Text {
            x: modelData; y: 60; width: 37; height: 36
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: (!root.matchNib && index < root.pinCode.length) ? root.pinCode.charAt(index) : "-"
            font.family: Theme.uiFont
            font.pixelSize: 30
            color: root.labelColor
        }
    }

    Rectangle {
        x: 282.5; y: 128; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 360.5; y: 128; width: 59.5; height: 24; radius: 6
        color: root.canVerify ? (verMa.pressed ? root.btnPressed : root.btnFill) : root.btnDisabledFill
        Text {
            anchors.centerIn: parent
            text: "Verify"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canVerify ? root.controlTextColor : root.disabledTextColor
        }
        MouseArea {
            id: verMa
            anchors.fill: parent
            enabled: root.canVerify
            onClicked: root.verifyClicked()
        }
    }
}
