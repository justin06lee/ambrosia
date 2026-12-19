import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 413
    implicitHeight: 338
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 0
        y: 1
        text: "Mail Message Import"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 29
        width: 413
        text: "Mail needs to import your messages. This might take\na few minutes. You won\u2019t be able to use Mail until the\nimport is finished."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 21
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 117
        width: 413
        text: "Click Continue to import your messages now, or click\nCancel to import later."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 21
        renderType: Text.QtRendering
    }
}
