import QtQuick
import Ambrosia
import TextEditor

// A small stepper on a sheet: one more by its upper half, one fewer by
// its lower.
Rectangle {
    id: stepper

    signal step(int by)

    width: 20
    height: 24
    radius: 6
    color: tap.pressed ? (Theme.dark ? "#2cffffff" : "#d8d8d8") : (Theme.dark ? "#18ffffff" : "#e7e7e7")
    opacity: enabled ? 1 : 0.45

    Glyph {
        anchors.centerIn: parent
        name: "chevronUpDown"
        size: 15
        weight: 1.9
        color: Theme.color.label.primary
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        onClicked: (mouse) => stepper.step(mouse.y < height / 2 ? 1 : -1)
    }
}
