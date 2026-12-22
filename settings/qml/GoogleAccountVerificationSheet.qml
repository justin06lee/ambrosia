// macOS 27.3 Golden Gate Google Account Verification sheet (InternetAccounts IAGoogleAuthTokenUI.nib 650x450).
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 650
    implicitHeight: 450

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false

    property string promptText: "Google requires verification to set up your account:"
    property bool doneEnabled: false

    signal helpRequested()
    signal cancelled()
    signal completed()

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: root.dark ? "#fbfbfb" : "#050505"
    readonly property color inkControl: root.dark ? "#e5e5e5" : "#222222"
    readonly property color inkDisabled: root.dark ? "#605f5f" : "#b7b7b7"
    readonly property color boxFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: "#cbcbcb"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: root.dark ? "#464444" : "#dadada"
    readonly property color btnDisabledBg: root.dark ? "#2c2a2a" : "#f5f5f5"
    readonly property color helpInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Prompt label (x=18, y=20, 314.5x16, 13pt)
    Text {
        x: 20
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.inkPrimary
    }

    // Verification web frame box (NSBox x=20, y=44, 610x342, 1pt #cbcbcb border)
    Rectangle {
        x: 20
        y: 44
        width: 610
        height: 342
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    // Circular Help button (x=20, y=406, 24x24, r=12)
    Rectangle {
        x: 20
        y: 406
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.helpInk
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }

    // Cancel button (x=486, y=406, 66x24, r=6)
    Rectangle {
        x: 486
        y: 406
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inkControl
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Done button (x=564, y=406, 66x24, r=6, disabled by default)
    Rectangle {
        x: 564
        y: 406
        width: 66
        height: 24
        radius: 6
        color: !root.doneEnabled ? root.btnDisabledBg : (doneMa.pressed ? root.btnPress : root.btnBg)

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.doneEnabled ? root.inkControl : root.inkDisabled
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            enabled: root.doneEnabled
            cursorShape: root.doneEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.completed()
        }
    }
}
