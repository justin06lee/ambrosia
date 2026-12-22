import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    implicitWidth: 366
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color hudFill: root.dark ? "#1c1c1c" : "#fbfbfb"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.hudFill
    }
}
