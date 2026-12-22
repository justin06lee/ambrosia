import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string captionLabel: "Label"

    implicitWidth: 31
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color textColor: root.dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 0
        y: 45
        width: root.width
        height: 15
        verticalAlignment: Text.AlignVCenter
        text: root.captionLabel
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
    }
}
