import QtQuick
import Ambrosia

// AirPort Utility Problem Info Popover (ProblemInfoViewController.nib, 216x75).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 216
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string titleText: "Label"
    property string detailText: "Multiline Label"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 176
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 44
        width: 176
        height: 22
        text: root.detailText
        font.family: Theme.uiFont
        font.pixelSize: 9
        font.variableAxes: ({ opsz: 9 })
        color: root.textPrimary
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }
}
