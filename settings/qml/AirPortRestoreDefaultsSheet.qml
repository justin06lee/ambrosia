import QtQuick
import Ambrosia

// AirPort Utility Restore Factory Defaults confirmation sheet (RestoreDefaultsSheetViewController, 508x204).
// Pixel-matched against macOS 26 AirPort Utility.app (RestoreDefaultsSheetViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark

    signal cancelled()
    signal continueClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 86
        y: 20
        width: 404
        wrapMode: Text.WordWrap
        text: "Restoring this Base Station to factory defaults erases\nits settings."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Text {
        x: 86
        y: 60
        width: 404
        wrapMode: Text.WordWrap
        text: "You'll need to set up this device again after restoring it to default\nsettings. Files on AirPort disks will not be affected, but you'll need\nto set up file sharing access for the disks.\n\nAre you sure you want to restore to default settings?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Rectangle {
        x: 319
        y: 160
        width: 78.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 409.5
        y: 160
        width: 78.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked() }
    }
}
