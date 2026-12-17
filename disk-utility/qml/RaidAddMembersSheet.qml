import QtQuick
import Ambrosia

// Disk Utility RAID Assistant "Disk Selection" add-members sheet, pixel-matched
// to macOS 26 Disk Utility's SURAIDSelectAddMembersSheetController.nib (535×377 pt).
Rectangle {
    id: root

    implicitWidth: 535
    implicitHeight: 377
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: "Disk Selection"
    property string cancelLabel: "Cancel"
    property string chooseLabel: "Choose"
    property bool chooseEnabled: true
    property alias boxContent: boxArea.data

    signal cancelled()
    signal chosen()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color boxBorder: Theme.dark ? "#1a1a1a" : "#e6e6e6"
    readonly property color cancelFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cancelInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color chooseFill: chooseEnabled ? "#007bff" : (Theme.dark ? "#262626" : "#ececec")

    Text {
        x: 20; y: 20; width: root.width - 40; height: 16
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    // NSBox container (x=20, y=44, w=495, h=269, 1 pt border, white custom fill)
    Rectangle {
        x: 20; y: 44; width: root.width - 40; height: root.height - 108
        color: "#ffffff"
        border.width: 1
        border.color: root.boxBorder

        Item {
            id: boxArea
            anchors.fill: parent
            anchors.margins: 1
            clip: true
        }
    }

    // Cancel button (x=362, y=333, w=70.5, h=24, r=6)
    Rectangle {
        x: root.width - 173; y: root.height - 44; width: 70.5; height: 24; radius: 6
        color: root.cancelFill

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            color: root.cancelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Choose default primary button (x=444.5, y=333, w=70.5, h=24, r=6)
    Rectangle {
        x: root.width - 90.5; y: root.height - 44; width: 70.5; height: 24; radius: 6
        color: root.chooseFill

        Text {
            anchors.centerIn: parent
            text: root.chooseLabel
            color: root.chooseEnabled ? "#ffffff" : (Theme.dark ? "#5c5c5c" : "#afafaf")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.chooseEnabled
            cursorShape: root.chooseEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.chosen()
        }
    }
}
