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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dddddd" : "#262626"
    readonly property color capInk: dark ? "#fafafa" : "#060606"
    readonly property color radioOff: dark ? "#343434" : "#dedede"
    readonly property color radioOn: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color dotCol: dark ? "#e3e2e2" : "#212121"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Radio 0: Add enough pages to fit all the photos
    Rectangle {
        x: 0; y: 0; width: 16; height: 16; radius: 8
        color: root.choiceIndex === 0 ? root.radioOn : root.radioOff
        Rectangle {
            visible: root.choiceIndex === 0
            anchors.centerIn: parent; width: 4.5; height: 4.5; radius: 2.25
            color: root.dotCol
        }
    }
    Text {
        x: 22; y: 0
        text: "Add enough pages to fit all the photos"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.NativeRendering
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
            anchors.centerIn: parent; width: 4.5; height: 4.5; radius: 2.25
            color: root.dotCol
        }
    }
    Text {
        x: 22; y: 18
        text: "Create an empty book"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.NativeRendering
    }
    MouseArea {
        x: 0; y: 18; width: 180; height: 17; cursorShape: Qt.PointingHandCursor
        onClicked: { root.choiceIndex = 1; root.choiceSelected(1) }
    }

    // Helper caption
    Text {
        x: 20; y: 34
        text: "You can add photos and pages as you wish"
        color: root.capInk; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.NativeRendering
    }
}
