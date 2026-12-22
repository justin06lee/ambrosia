import QtQuick
import Ambrosia

// Device not configured setup prompt pane (macOS 27.3 DeviceNotConfiguredViewController, 480x272).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"

    signal openInFilesRequested()

    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 36
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: "Set up " + root.deviceName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        font.weight: Font.Bold
    }

    Text {
        x: 0
        y: 84
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib
              ? "Use Finder to finish setting up your device."
              : "Use Files to finish setting up your device."
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 183.5
        y: 124
        width: 113
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "Open in Finder" : "Open in Files"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.openInFilesRequested()
        }
    }
}
