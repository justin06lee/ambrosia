import QtQuick
import Calendar

// A reminder's circle among the events, in its list's color: empty until
// the reminder is done, then filled with a check. A click ticks it, or
// takes the tick away. (Ours, in a Mac's manner.)
Item {
    id: tick

    property color tint
    property bool done: false
    // On a chosen row's fill: drawn in white.
    property bool chosen: false
    signal toggled()

    width: 12
    height: 12
    Accessible.role: Accessible.CheckBox
    Accessible.name: qsTr("Completed")
    Accessible.checked: done

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: !tick.done ? "transparent" : tick.chosen ? "#ffffff" : tick.tint
        border.width: 1.5
        border.color: tick.chosen ? "#ffffff" : tick.tint
    }
    Glyph {
        visible: tick.done
        anchors.centerIn: parent
        name: "check"
        size: 9
        color: tick.chosen ? tick.tint : "#ffffff"
    }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        onClicked: tick.toggled()
    }
}
