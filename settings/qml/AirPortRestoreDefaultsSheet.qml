import QtQuick
import Ambrosia

// AirPort Utility Restore Factory Defaults confirmation sheet (RestoreDefaultsSheetViewController, 508x204).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app (RestoreDefaultsSheetViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal cancelled()
    signal continueClicked()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color defaultBtnFill: dark ? "#353333" : "#ebebeb"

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
        radius: 7
        color: root.defaultBtnFill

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
        radius: 7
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
