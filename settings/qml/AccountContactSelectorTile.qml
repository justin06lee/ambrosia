import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string primaryLabel: "Label"
    property string secondaryLabel: "Label"

    implicitWidth: 100
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color textColor: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 2
        y: 83
        width: 96
        height: 15
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.primaryLabel
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
        elide: Text.ElideRight
    }

    Text {
        x: 2
        y: 102
        width: 96
        height: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.secondaryLabel
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Normal
        elide: Text.ElideRight
    }
}
