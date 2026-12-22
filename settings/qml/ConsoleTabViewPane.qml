import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int activeTab: 0

    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color pillFill: root.dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 0
        y: 9.5
        width: root.width
        height: 1
        color: root.ruleColor
    }

    Rectangle {
        x: (root.width - width) / 2
        y: 0
        width: 32
        height: 24
        radius: 6
        color: root.pillFill

        Rectangle {
            x: 0
            y: 9.5
            width: parent.width
            height: 1
            color: root.dark ? "#4e4c4c" : "#d3d3d3"
        }
    }
}
