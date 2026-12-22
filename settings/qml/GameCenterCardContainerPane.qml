import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    implicitWidth: 480
    implicitHeight: 526
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color cardFill: root.dark ? "#252525" : "#f7f7f7"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 20; y: 20; width: 440; height: 442; radius: 10
        color: root.cardFill
    }
}
