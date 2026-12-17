import QtQuick
import Ambrosia

// AirPort Utility Restart Base Station confirmation sheet (RestartBaseStationViewController, 508x141).
// Pixel-matched against macOS 26 AirPort Utility.app (RestartBaseStationViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool suppressWarning: false

    signal cancelled()
    signal continueClicked(bool suppressWarning)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkGlyph: dark ? "#e1e1e1" : "#202020"

    Text {
        x: 86
        y: 20
        width: 404
        wrapMode: Text.WordWrap
        text: "The device and its network services will be temporarily\nunavailable. Are you sure you want to continue?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Item {
        x: 20
        y: 101
        width: 215
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.suppressWarning ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.suppressWarning
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "Do not show this warning again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.suppressWarning = !root.suppressWarning }
    }

    Rectangle {
        x: 319
        y: 97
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
        y: 97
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
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked(root.suppressWarning) }
    }
}
