// macOS 27.3 Revert to Defaults confirmation sheet — pixel-matched to
// AskRevertToDefaultsPanel-win-425x140 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 425
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string titleText: ""
    property string detailText: ""

    signal helpClicked()
    signal cancelled()
    signal resetConfirmed()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subColor: dark ? "#dad9d9" : "#515151"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 94
        y: 20
        width: 313
        height: 15
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        color: root.textColor
        elide: Text.ElideRight
    }

    Text {
        x: 94
        y: 43
        width: 313
        height: 36
        text: root.detailText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.subColor
        wrapMode: Text.WordWrap
    }

    // Help ? circle button (20,96 24x24, r: 12)
    Rectangle {
        x: 20
        y: 96
        width: 24
        height: 24
        radius: 12
        color: revHelpMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: revHelpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    // Cancel button (184,96 70x24, r: 6)
    Rectangle {
        x: 184
        y: 96
        width: 70
        height: 24
        radius: 6
        color: revCancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: revCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Reset To Defaults button (266,96 139x24, r: 6)
    Rectangle {
        x: 266
        y: 96
        width: 139
        height: 24
        radius: 6
        color: revResetMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Reset To Defaults"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: revResetMa
            anchors.fill: parent
            onClicked: root.resetConfirmed()
        }
    }
}
