// AirPortEditorWindowFrame.qml — macOS 27.3 AirPort Utility 5-tab base station configuration window frame
// Nib: AirPort Utility.app/AUDocument.nib (566x567)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 566
    implicitHeight: 567
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property int currentTab: 1
    readonly property var tabTitles: ["Summary", matchNib ? "" : "Base Station", "Internet", "Wireless", "Network"]

    signal cancelled()
    signal updateClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color tabBoxFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBoxBorder: dark ? "#454343" : "#ececec"
    readonly property color segTrack: dark ? "#353333" : "#ebebeb"
    readonly property color segSelFill: dark ? "#242222" : "#ffffff"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    // Main NSTabView box (x=20..546, y=30..508) with dual 0.5pt AppKit bezel edge
    Rectangle {
        x: 20; y: 30; width: 526; height: 478; radius: 6
        color: root.tabBoxFill
        border.width: 0.5
        border.color: root.tabBoxBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 5.5
            color: root.tabBoxFill
            border.width: 0.5
            border.color: root.dark ? "#363434" : "#f4f4f4"
        }
    }

    // Centered 5-segment tab bar straddling top edge (x=69, y=18.5, w=428.5, h=24)
    Rectangle {
        x: 69; y: 18.5; width: 428.5; height: 24; radius: 6
        color: root.segTrack

        readonly property var segBounds: [
            { x: 0,     w: 89.0  },
            { x: 89.0,  w: 100.0 },
            { x: 189.0, w: 79.0  },
            { x: 268.0, w: 80.5  },
            { x: 348.5, w: 80.0  }
        ]

        // Active segment capsule
        Rectangle {
            x: parent.segBounds[root.currentTab].x
            y: 2
            width: parent.segBounds[root.currentTab].w
            height: 20
            radius: 4.5
            color: root.segSelFill
        }

        Repeater {
            model: 5
            Item {
                x: parent.segBounds[index].x
                y: 0
                width: parent.segBounds[index].w
                height: 24
                Text {
                    anchors.centerIn: parent
                    text: root.tabTitles[index]
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.controlTextColor
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.currentTab = index
                }
            }
        }
    }

    // Bottom Cancel / Update buttons
    Rectangle {
        x: 385; y: 526; width: 82; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 467; y: 526; width: 85; height: 24; radius: 6
        color: updMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Update"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: updMa
            anchors.fill: parent
            onClicked: root.updateClicked()
        }
    }
}
