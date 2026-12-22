import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string suggestionLabel: "Label"

    implicitWidth: 306
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color textColor: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 0
        y: 50.5
        width: root.width
        height: 15
        verticalAlignment: Text.AlignVCenter
        text: root.suggestionLabel
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        elide: Text.ElideRight
    }
}
