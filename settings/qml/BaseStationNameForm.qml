// macOS 27.3 AirPort Network & Base Station Name form — pixel-matched to
// AirPort Utility.app/NetworkAndDeviceNameNSViewController.nib (636x65) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 65
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string networkName: ""
    property string baseStationName: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 17
        y: 8
        width: 228
        height: 17
        text: "Network Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 248
        y: 4
        width: 225
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.networkName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.networkName = text
        }
    }

    Text {
        x: 17
        y: 40
        width: 228
        height: 17
        text: "Base Station Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 248
        y: 36
        width: 225
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.baseStationName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.baseStationName = text
        }
    }
}
