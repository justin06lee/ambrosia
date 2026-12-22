import QtQuick
import Ambrosia

// Device phone numbers & serial number identifiers row (macOS 27.3 DeviceMoreIdentifiersViewController, 700x80).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceType: "%@"
    property string phone1: "+1 (xxx) xxx-xxxx"
    property string phone2: "+1 (xxx) xxx-xxxx"
    property string serialNumber: "Label"

    signal serialCycleRequested()

    implicitWidth: 700
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color valueInk: root.dark ? "#a7a6a6" : "#707070"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 1
        width: 140
        horizontalAlignment: Text.AlignRight
        text: "About this " + root.deviceType + ":"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 150
        y: 0
        text: "Phone Number 1:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 258
        y: 0
        text: root.phone1
        color: root.valueInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 150
        y: 32
        text: "Phone Number 2:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 259.5
        y: 32
        text: root.phone2
        color: root.valueInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 148
        y: 64
        text: "Serial Number:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13

        MouseArea {
            anchors.fill: parent
            onClicked: root.serialCycleRequested()
        }
    }

    Text {
        x: 246
        y: 64
        text: root.serialNumber
        color: root.valueInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
