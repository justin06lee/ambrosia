import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string resultText: "0"

    implicitWidth: 314
    implicitHeight: 46
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color textColor: root.dark ? "#ffffff" : "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.resultText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 36
        font.weight: Font.Normal
    }
}
