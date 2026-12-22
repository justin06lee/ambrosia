import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headlineText: "DO NOT LOCALIZE"
    property string detailText: "DO NOT LOCALIZE"

    implicitWidth: 550
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 20
        y: 20
        width: root.width - 40
        text: root.headlineText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        elide: Text.ElideRight
    }

    Text {
        x: 40
        y: 56
        width: root.width - 80
        text: root.detailText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        elide: Text.ElideRight
    }
}
