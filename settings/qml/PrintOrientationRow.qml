// macOS 27.3 Print Dialog Orientation row — pixel-matched to PMOrientation-view-478x30
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    // -1 = unselected (matches nib default), 0 = Portrait, 1 = Landscape
    property int selectedOrientation: -1

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#ffffff" : "#000000"
    readonly property color optionText: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color radioOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color radioOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color dotColor: dark ? "#e7e7e7" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 7
        width: 110
        height: 16
        text: "Orientation"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleColor
        verticalAlignment: Text.AlignVCenter
    }

    // Portrait radio option
    Item {
        x: 295
        y: 5
        width: 74
        height: 20

        Rectangle {
            x: 0
            y: 2
            width: 16
            height: 16
            radius: 8
            color: root.selectedOrientation === 0 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.selectedOrientation === 0
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.dotColor
            }
        }

        Text {
            x: 25
            y: 2
            width: 52
            height: 16
            text: "Portrait"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.optionText
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedOrientation = 0
        }
    }

    // Landscape radio option
    Item {
        x: 374
        y: 5
        width: 96
        height: 20

        Rectangle {
            x: 0
            y: 2
            width: 16
            height: 16
            radius: 8
            color: root.selectedOrientation === 1 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.selectedOrientation === 1
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.dotColor
            }
        }

        Text {
            x: 25
            y: 2
            width: 72
            height: 16
            text: "Landscape"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.optionText
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedOrientation = 1
        }
    }
}
