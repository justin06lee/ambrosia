import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "DO NOT LOCALIZE"
    property string bodyText: "DO NOT LOCALIZE"

    implicitWidth: 600
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color textColor: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: (root.width - width) / 2
        y: 26
        width: 162
        horizontalAlignment: Text.AlignHCenter
        text: root.titleText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
    }

    Text {
        x: (root.width - width) / 2
        y: 67
        width: 100
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.bodyText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }
}
