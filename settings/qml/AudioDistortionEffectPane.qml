import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 581
    implicitHeight: 490
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string effectTitle: "Distortion"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 220
        y: 6
        width: 141
        height: 20
        text: root.effectTitle
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 17
        color: root.primaryText
    }
}
