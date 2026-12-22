import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headerTitle: "Label"

    implicitWidth: 412
    implicitHeight: 183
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
        y: 0
        width: root.width
        text: root.headerTitle
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 34
        font.weight: Font.Normal
        elide: Text.ElideRight
    }
}
