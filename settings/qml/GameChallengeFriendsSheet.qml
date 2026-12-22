import QtQuick
import Ambrosia

// Game Center challenge friends picker sheet (macOS 27.3 GKDashboardChallengePlayerPickerViewController_OSX, 480x272).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Challenge Friends"
    property string descriptionText: root.matchNib
                                     ? "Description Label"
                                     : "Choose friends to challenge on this score."

    signal cancelled()
    signal customMessageRequested()
    signal sendRequested()

    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 8
        width: 440
        horizontalAlignment: Text.AlignHCenter
        text: root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 16
    }

    Text {
        x: 20
        y: 28
        width: 440
        horizontalAlignment: Text.AlignHCenter
        text: root.descriptionText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Player list slot (480x172)
    Item {
        x: 0
        y: 52
        width: 480
        height: 172
    }

    Rectangle {
        x: 175
        y: 236
        width: 66
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 253
        y: 236
        width: 140
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Custom Message..."
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea { anchors.fill: parent; onClicked: root.customMessageRequested() }
    }

    Rectangle {
        x: 405
        y: 236
        width: 55
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Send"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea { anchors.fill: parent; onClicked: root.sendRequested() }
    }
}
