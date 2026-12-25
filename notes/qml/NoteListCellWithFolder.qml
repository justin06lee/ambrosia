import QtQuick
import Ambrosia

// Notes list row cell with folder badge, pixel-matched to macOS 27.3 Notes'
// ICMNoteListCellWithFolderView.nib (300×68 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 300
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string noteTitle: "Do not localize"
    property string dateText: "Do not localize"
    property string snippetText: "Do not localize"
    property string folderName: "Do not localize"

    signal clicked()

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: dark ? "#d9d9d9" : "#4e4e4e"
    readonly property color iconInk: dark ? "#a7a7a7" : "#8d8d8d"

    Text {
        x: 19; y: 8.5; width: root.width - 44; height: 16
        text: root.noteTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 19; y: 27.5; width: 88; height: 15
        text: root.dateText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 111; y: 27.5; width: root.width - 139; height: 15
        text: root.snippetText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Folder outline glyph (x=19.5, y=46, 14.5×12)
    Canvas {
        x: 19; y: 45.5; width: 16; height: 13
        property color strokeCol: root.iconInk
        onStrokeColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = strokeCol
            ctx.lineWidth = 1.15
            ctx.lineJoin = "round"
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(1.2, 3.0)
            ctx.quadraticCurveTo(1.2, 1.2, 3.0, 1.2)
            ctx.lineTo(5.6, 1.2)
            ctx.lineTo(7.1, 2.8)
            ctx.lineTo(12.5, 2.8)
            ctx.quadraticCurveTo(14.0, 2.8, 14.0, 4.3)
            ctx.lineTo(14.0, 10.3)
            ctx.quadraticCurveTo(14.0, 11.8, 12.5, 11.8)
            ctx.lineTo(2.7, 11.8)
            ctx.quadraticCurveTo(1.2, 11.8, 1.2, 10.3)
            ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(1.5, 4.5)
            ctx.lineTo(13.7, 4.5)
            ctx.stroke()
        }
    }

    Text {
        x: 38; y: 45.5; width: root.width - 66; height: 15
        text: root.folderName
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
