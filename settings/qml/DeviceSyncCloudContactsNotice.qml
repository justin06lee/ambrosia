import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "DO NOT LOCALIZE"
    property string detailText: "DO NOT LOCALIZE"

    implicitWidth: 550
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryText: root.dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 20; y: 20; width: 510; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.titleText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Text {
        x: 40; y: 56; width: 470; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.detailText
        color: root.secondaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
}
