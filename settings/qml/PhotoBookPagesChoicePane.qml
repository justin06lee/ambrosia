import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 298
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int choiceIndex: 0
    signal choiceSelected(int index)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color radioOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color radioOn: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color dotCol: dark ? "#e7e7e7" : "#2c2c2c"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Radio 0: Add enough pages to fit all the photos
    Rectangle {
        x: 0; y: 0; width: 16; height: 16; radius: 8
        color: root.choiceIndex === 0 ? root.radioOn : root.radioOff
        Rectangle {
            visible: root.choiceIndex === 0
            anchors.centerIn: parent; width: 5.5; height: 5.5; radius: 2.75
            color: root.dotCol
        }
    }
    Text {
        x: 21; y: 1
        text: "Add enough pages to fit all the photos"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }
    MouseArea {
        x: 0; y: 0; width: 260; height: 17; cursorShape: Qt.PointingHandCursor
        onClicked: { root.choiceIndex = 0; root.choiceSelected(0) }
    }

    // Radio 1: Create an empty book
    Rectangle {
        x: 0; y: 18; width: 16; height: 16; radius: 8
        color: root.choiceIndex === 1 ? root.radioOn : root.radioOff
        Rectangle {
            visible: root.choiceIndex === 1
            anchors.centerIn: parent; width: 5.5; height: 5.5; radius: 2.75
            color: root.dotCol
        }
    }
    Text {
        x: 21; y: 19
        text: "Create an empty book"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }
    MouseArea {
        x: 0; y: 18; width: 180; height: 17; cursorShape: Qt.PointingHandCursor
        onClicked: { root.choiceIndex = 1; root.choiceSelected(1) }
    }

    // Helper caption
    Text {
        x: 20; y: 35
        text: "You can add photos and pages as you wish"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
}
