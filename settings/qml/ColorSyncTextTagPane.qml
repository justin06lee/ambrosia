import QtQuick
import Ambrosia

// ColorSync Utility ICC Text Tag Inspector pane (TextTag.nib, 400x120).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string tagText: ""
    property bool readOnly: false

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20
        y: 20
        width: 360
        height: 80
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 1
            contentWidth: width
            contentHeight: Math.max(height, editor.paintedHeight + 8)
            clip: true

            TextEdit {
                id: editor
                x: 4
                y: 4
                width: parent.width - 8
                height: Math.max(parent.height - 8, paintedHeight)
                text: root.tagText
                readOnly: root.readOnly
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.textPrimary
                onTextChanged: if (text !== root.tagText) root.tagText = text
            }
        }
    }
}
