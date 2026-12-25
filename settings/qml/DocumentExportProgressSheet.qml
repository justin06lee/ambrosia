// macOS 27.3 Document Export Progress sheet (CRLProgressPanel-win-344x81).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 344
    implicitHeight: 81
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: ""
    property real progress: 0.0

    Text {
        visible: root.statusText.length > 0
        x: 89
        y: 22
        width: 205
        elide: Text.ElideRight
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Horizontal progress bar: x=89..294 (w=205), y=47..53 (h=6), r=3
    Rectangle {
        id: track
        x: 89
        y: 47
        width: 205
        height: 6
        radius: 3
        color: root.dark ? "#3d3b3b" : "#dfdfdf"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 2.5
            color: root.dark ? "#353333" : "#f0f0f0"
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3, Math.min(parent.width, parent.width * root.progress))
                height: parent.height
                radius: 2.5
                color: "#aaaaaa"
            }
        }
    }
}
