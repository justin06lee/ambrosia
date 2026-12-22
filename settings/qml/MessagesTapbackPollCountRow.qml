import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string countText: "999"

    implicitWidth: 132
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color countColor: root.dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 0
        y: 4.5
        width: root.width - 26
        height: 15
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.countText
        color: root.countColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
    }
}
