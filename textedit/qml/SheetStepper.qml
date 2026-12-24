import QtQuick
import Ambrosia
import TextEditor

// A small stepper on a sheet (macOS 27.3): one more by its upper half, one
// fewer by its lower.
Rectangle {
    id: stepper

    property bool dark: Theme.dark
    property bool downEnabled: true
    signal step(int by)

    width: 20
    height: 24
    radius: 6
    color: !enabled ? (dark ? "#323030" : "#f5f5f5")
         : (tap.pressed ? (dark ? "#4a4747" : "#dcdcdc") : (dark ? "#3d3a3a" : "#ebebeb"))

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
            color: stepper.dark ? "#323030" : "#f5f5f5"
        }
    }

    Rectangle {
        x: 3
        y: Math.round(parent.height / 2) - 0.25
        width: parent.width - 6
        height: 0.5
        color: stepper.dark ? "#545252" : "#cbcbcb"
        opacity: stepper.enabled ? 1 : 0.7
    }

    Glyph {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.5 - 12
        name: "chevronDown"
        rotation: 180
        size: 12.5
        weight: 2.2
        color: Theme.color.label.primary
        opacity: stepper.enabled ? 1 : 0.35
    }
    Glyph {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.5 - 0.5
        name: "chevronDown"
        size: 12.5
        weight: 2.2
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
