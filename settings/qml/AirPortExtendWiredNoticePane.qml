import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string noticeText: "Extend Wired PLUG IN WAN PORT"

    implicitWidth: 636
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 209; y: 91; width: 217; height: 17
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.noticeText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
}
