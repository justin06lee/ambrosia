import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 413
    implicitHeight: 338
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 0
        y: 0
        text: "Mail Message Import"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 28
        width: 413
        text: "Mail needs to import your messages. This might take\na few minutes. You won\u2019t be able to use Mail until the\nimport is finished."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 22
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 116
        width: 413
        text: "Click Continue to import your messages now, or click\nCancel to import later."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 22
        renderType: Text.QtRendering
    }
}
