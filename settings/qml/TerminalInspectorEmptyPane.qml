// Terminal Inspector Empty Pane (macOS 27.3 TTInspector-view-299x293)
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fgColor: dark ? "#828181" : "#919191"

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
