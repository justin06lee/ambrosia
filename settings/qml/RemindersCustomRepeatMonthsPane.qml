import QtQuick
import Ambrosia

// macOS 27.3 Reminders Custom Repeat Monthly Pane — pixel-matched to TTRMCustomRepeatMonthsView-view-257x219 (257x219pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    // -1 = unselected (matches nib default), 0 = Each, 1 = On the
    property int selectedMode: -1
    signal modeChanged(int mode)

    width: 257
    height: 219
    implicitWidth: 257
    implicitHeight: 219
    color: dark ? "#242222" : "#ffffff"

    // Row 1: Each
    Item {
        x: 0
        y: 20
        width: 120
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.selectedMode === 0
                ? Theme.accent.bg
                : (root.dark ? "#393838" : "#e6e6e6")

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: "#ffffff"
                visible: root.selectedMode === 0
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Each"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.selectedMode = 0
                root.modeChanged(0)
            }
        }
    }

    // Row 2: On the
    Item {
        x: 0
        y: 195
        width: 120
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.selectedMode === 1
                ? Theme.accent.bg
                : (root.dark ? "#393838" : "#e6e6e6")

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: "#ffffff"
                visible: root.selectedMode === 1
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "On the"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.selectedMode = 1
                root.modeChanged(1)
            }
        }
    }
}
