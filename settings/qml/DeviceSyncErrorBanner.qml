import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "DO NOT LOCALIZE"
    property string detailText: "DO NOT LOCALIZE"

    implicitWidth: 600
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 200; y: 26; width: 200; height: 21
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.titleText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 18
        renderType: Text.NativeRendering
    }

    Text {
        x: 250; y: 67; width: 100
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: root.detailText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
}
