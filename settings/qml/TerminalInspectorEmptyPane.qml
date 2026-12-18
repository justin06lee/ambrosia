// Terminal Inspector Empty Pane (macOS 26 TTInspector-view-299x293)
// 299x293 pt centered "Not Applicable" empty state for Terminal's Inspector tabs.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 299
    implicitHeight: 293
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string emptyText: "Not Applicable"

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fgColor: dark ? "#808080" : "#8b8b8b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 134.5
        text: root.emptyText
        color: root.fgColor
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
    }
}
