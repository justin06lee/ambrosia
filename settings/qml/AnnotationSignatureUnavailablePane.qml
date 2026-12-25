import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AnnotationKit Signature Unavailable pane (AKSignaturesView.nib, 163x137).
Item {
    id: root
    implicitWidth: 163
    implicitHeight: 137
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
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
        font.variableAxes: ({ opsz: 13 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.NativeRendering
    }
}
