import QtQuick
import Ambrosia
import TextEditor

// A small stepper on a sheet: one more by its upper half, one fewer by
// its lower.
Rectangle {
    id: stepper

    property bool downEnabled: true
    signal step(int by)

    width: 20
    height: 24
    radius: 6
    color: !enabled ? (Theme.dark ? "#333131" : "#f6f6f6")
         : (tap.pressed ? (Theme.dark ? "#55524e" : "#d8d8d8") : (Theme.dark ? "#3d3a3a" : "#efefef"))

    Item {
        visible: stepper.enabled && !stepper.downEnabled
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: parent.height / 2
        clip: true
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: stepper.height
            radius: stepper.radius
            color: Theme.dark ? "#333131" : "#f6f6f6"
        }
    }

    Rectangle {
        x: 3
        y: Math.round(parent.height / 2) - 0.5
        width: parent.width - 6
        height: 1
        color: Theme.dark ? "#605d5d" : "#d2d2d2"
        opacity: stepper.enabled ? 1 : 0.7
    }

    Glyph {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.5 - 11
        name: "chevronDown"
        rotation: 180
        size: 11
        weight: 1.9
        color: Theme.color.label.primary
        opacity: stepper.enabled ? 1 : 0.35
    }
    Glyph {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.5
        name: "chevronDown"
        size: 11
        weight: 1.9
        color: Theme.color.label.primary
        opacity: stepper.enabled && stepper.downEnabled ? 1 : 0.35
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: (mouse) => {
            const by = mouse.y < height / 2 ? 1 : -1;
            if (by > 0 || stepper.downEnabled)
                stepper.step(by);
        }
    }
}
