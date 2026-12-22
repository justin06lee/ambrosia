import QtQuick
import Ambrosia

// Graph node library & help split view (macOS 27.3 GFNodeManagerView, 200x260).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string helpText: "?"

    implicitWidth: 200
    implicitHeight: 260
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color wellEven: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellOdd: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color lowerBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color headerTopLine: root.dark ? "#222222" : "#fbfbfb"
    readonly property color headerRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color colDiv: root.dark ? "#424242" : "#e5e5e5"
    readonly property color dimpleColor: root.dark ? "#3a3939" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top striped node list (200x178)
    Item {
        x: 0
        y: 0
        width: 200
        height: 178

        Rectangle {
            anchors.fill: parent
            color: root.wellEven
            border.width: 1
            border.color: root.wellBorder
        }

        Rectangle {
            x: 0
            y: 0
            width: 199
            height: 29
            color: root.wellEven

            Rectangle { x: 0; y: 0; width: parent.width; height: 1; color: root.headerTopLine }
            Rectangle { x: 0; y: 28; width: parent.width; height: 1; color: root.headerRule }

            Text {
                x: 11
                y: 7
                text: "Name"
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Rectangle { x: 198; y: 7; width: 1; height: 15; color: root.colDiv }
        }

        Item {
            x: 1
            y: 29
            width: 198
            height: 148
            clip: true

            Repeater {
                model: 10
                delegate: Rectangle {
                    x: 0
                    y: index * 16
                    width: 198
                    height: 16
                    color: (index % 2 === 1) ? root.wellOdd : root.wellEven
                }
            }
        }
    }

    // NSSplitView dimple
    Rectangle {
        x: 97.5
        y: 180
        width: 5
        height: 5
        radius: 2.5
        color: root.dimpleColor
    }

    // Bottom bordered description well (200x73)
    Rectangle {
        x: 0
        y: 187
        width: 200
        height: 73
        color: root.wellEven
        border.width: 1
        border.color: root.lowerBorder

        Text {
            x: 6
            y: 3
            width: 188
            wrapMode: Text.WordWrap
            text: root.helpText
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
        }
    }
}
