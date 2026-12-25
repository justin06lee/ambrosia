import QtQuick
import Ambrosia

// Disk Utility RAID Assistant "Disk Selection" add-members sheet, pixel-matched
// to macOS 27.3 Disk Utility's SURAIDSelectAddMembersSheetController.nib (535×377 pt).
Rectangle {
    id: root

    implicitWidth: 535
    implicitHeight: 377
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#272727" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string heading: "Disk Selection"
    property string cancelLabel: "Cancel"
    property string chooseLabel: "Choose"
    property bool chooseEnabled: true
    property alias boxContent: boxArea.data

    signal cancelled()
    signal chosen()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBorder: dark ? "#1a1a1a" : "#e6e6e6"
    readonly property color cancelFill: dark ? "#3e3e3e" : "#efefef"
    readonly property color cancelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color chooseFill: chooseEnabled
        ? (activeControls ? Theme.accent.bg : cancelFill)
        : (dark ? "#323232" : "#f7f7f7")

    Text {
        x: 20; y: 20; width: root.width - 40; height: 16
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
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

    // Cancel button (x=362, y=333, w=70.5, h=24, r=7)
    Rectangle {
        x: root.width - 173; y: root.height - 44; width: 70.5; height: 24; radius: 7
        color: root.cancelFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.cancelLabel
            color: root.cancelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Choose default primary button (x=444.5, y=333, w=70.5, h=24, r=7)
    Rectangle {
        x: root.width - 90.5; y: root.height - 44; width: 70.5; height: 24; radius: 7
        color: root.chooseFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.chooseLabel
            color: root.chooseEnabled ? (root.activeControls ? "#ffffff" : root.cancelInk) : (root.dark ? "#6e6e6e" : "#c3c3c3")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.chooseEnabled
            cursorShape: root.chooseEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.chosen()
        }
    }
}
