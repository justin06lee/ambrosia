import QtQuick
import Ambrosia

// AirPort Utility Restart Base Station confirmation sheet (RestartBaseStationViewController, 508x141).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app (RestartBaseStationViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool suppressWarning: false

    signal cancelled()
    signal continueClicked(bool suppressWarning)

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color defaultBtnFill: "#017aff"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#0d7eff" : "#0078fb"
    readonly property color checkGlyph: "#ffffff"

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
        color: root.defaultBtnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: "#ffffff"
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
