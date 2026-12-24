import QtQuick
import Ambrosia

// Notes list cell with thumbnail image and folder badge, pixel-matched to macOS 27.3
// Notes' ICMNoteListCellWithImageAndFolderView.nib (300×68 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 300
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: "New Note"
    property string dateText: "Today"
    property string snippet: "No additional text"
    property string folderName: "Notes"
    property url thumbnailSource: ""

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color dateInk: dark ? "#fbfbfb" : "#050505"
    readonly property color snippetInk: dark ? "#d9d9d9" : "#4e4e4e"
    readonly property color folderInk: dark ? "#d9d9d9" : "#4e4e4e"
    readonly property color iconInk: dark ? "#a7a7a7" : "#8d8d8d"

    Text {
        x: 19; y: 8; width: 218; height: 16
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 19; y: 27; width: 88; height: 15
        text: root.dateText
        color: root.dateInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 111; y: 27; width: 122; height: 15
        text: root.snippet
        color: root.snippetInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Folder outline icon
    Canvas {
        x: 19; y: 45.5; width: 15; height: 13
        property color ink: root.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.2
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(1.5, 3.0)
            ctx.lineTo(1.5, 2.0)
            ctx.quadraticCurveTo(1.5, 1.0, 2.5, 1.0)
            ctx.lineTo(5.8, 1.0)
            ctx.lineTo(7.3, 2.6)
            ctx.lineTo(12.5, 2.6)
            ctx.quadraticCurveTo(13.5, 2.6, 13.5, 3.6)
            ctx.lineTo(13.5, 10.8)
            ctx.quadraticCurveTo(13.5, 11.8, 12.5, 11.8)
            ctx.lineTo(2.5, 11.8)
            ctx.quadraticCurveTo(1.5, 11.8, 1.5, 10.8)
            ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(1.5, 4.2); ctx.lineTo(13.5, 4.2)
            ctx.stroke()
        }
    }

    Text {
        x: 38; y: 45; width: 198; height: 15
        text: root.folderName
        color: root.folderInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Image {
        visible: root.thumbnailSource.toString().length > 0
        x: 244; y: 7; width: 53; height: 53
        source: root.thumbnailSource
        fillMode: Image.PreserveAspectCrop
        clip: true
    }
}
