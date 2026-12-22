import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 2661
    implicitHeight: 97
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color topBorder: dark ? "#353535" : "#fbfbfb"
    readonly property color sideBotBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrRule: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubShadow: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color colDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color hdrText: dark ? "#dad9d9" : "#515151"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Outer 1pt scroll view bezel
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 1
        color: root.topBorder
    }
    Rectangle {
        x: 0; y: parent.height - 1; width: parent.width; height: 1
        color: root.sideBotBorder
    }
    Rectangle {
        x: 0; y: 1; width: 1; height: parent.height - 2
        color: root.sideBotBorder
    }
    Rectangle {
        x: parent.width - 1; y: 1; width: 1; height: parent.height - 2
        color: root.sideBotBorder
    }

    // Header bottom rule (y=28, 1pt + subtle 0.5pt drop)
    Rectangle {
        x: 1; y: 28; width: parent.width - 2; height: 1
        color: root.hdrRule
    }
    Rectangle {
        x: 1; y: 29; width: parent.width - 2; height: 0.5
        color: root.hdrSubShadow
    }

    // Column titles & dividers
    readonly property var columns: [
        { label: "Title", x: 14, divX: 483 },
        { label: "Artist", x: 492, divX: 961 },
        { label: "Album", x: 970, divX: 1439 },
        { label: "Time", x: 1448, divX: 1917 },
        { label: "Genre", x: 1926, divX: 2395 },
        { label: "Size", x: 2404, divX: 2462 },
        { label: "Last Play...", x: 2471, divX: 2533 }
    ]

    Repeater {
        model: root.columns
        delegate: Item {
            required property var modelData
            Text {
                x: modelData.x
                y: 8
                height: 14
                text: modelData.label
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: root.hdrText
            }
            Rectangle {
                x: modelData.divX
                y: 8
                width: 1
                height: 13
                color: root.colDiv
            }
        }
    }
}
