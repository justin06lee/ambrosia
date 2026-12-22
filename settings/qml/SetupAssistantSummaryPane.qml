import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string summaryLabel: "Label"

    implicitWidth: 500
    implicitHeight: 463
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color textPrimary: root.dark ? "#e3e3e3" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 0
        y: 0
        width: root.width
        height: 300
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    Text {
        x: 0
        y: 330
        width: root.width
        text: root.summaryLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        elide: Text.ElideRight
    }
}
