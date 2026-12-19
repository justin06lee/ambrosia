import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 163
    implicitHeight: 137
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property string message: "A trackpad or camera is\nrequired to create a\nsignature."

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color subInk: dk ? "#d1d1d1" : "#3e3e3e"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 6; y: 1; width: 151
        horizontalAlignment: Text.AlignHCenter
        text: root.message
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.QtRendering
    }
}
