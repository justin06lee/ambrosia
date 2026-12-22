import QtQuick
import QtQuick.Shapes
import Ambrosia
import Preview
import "markup.mjs" as Markup

// Markup's marks over a picture, in the picture's pixels and scaled with
// it: each drawn from markup.mjs's paths (the App draws the same into the
// picture when it is saved), the stroke being sketched after them, and the
// words being typed in a box of their own.
Item {
    id: sheet

    required property var view
    // The stroke being drawn by hand: a mark, not yet among the others.
    property var stroke: null
    readonly property var drawn: stroke ? view.marks.concat([stroke]) : view.marks
    readonly property alias entry: entry

    // How tall words stand at a width and size.
    function heightOf(mark) {
        measure.font.pixelSize = mark.size;
        measure.width = mark.w;
        measure.text = mark.text === "" ? " " : mark.text;
        return Math.ceil(measure.contentHeight);
    }

    width: view.shown.width
    height: view.shown.height
    scale: view.zoom
    transformOrigin: Item.TopLeft

    Repeater {
        model: sheet.drawn

        Item {
            id: item
            required property var modelData
            required property int index
            readonly property bool words: modelData.kind === "text"
            readonly property bool isMask: modelData.kind === "mask"
            readonly property bool isLoupe: modelData.kind === "loupe"
            width: sheet.width
            height: sheet.height

            // Spotlight mask dims everything outside the highlighted rectangle.
            Item {
                visible: item.isMask
                anchors.fill: parent
                readonly property real mx: item.isMask ? item.modelData.x : 0
                readonly property real my: item.isMask ? item.modelData.y : 0
                readonly property real mw: item.isMask ? item.modelData.w : 0
                readonly property real mh: item.isMask ? item.modelData.h : 0
                Rectangle { x: 0; y: 0; width: parent.width; height: Math.max(0, parent.my); color: "#73000000" }
                Rectangle { x: 0; y: parent.my + parent.mh; width: parent.width; height: Math.max(0, parent.height - parent.my - parent.mh); color: "#73000000" }
                Rectangle { x: 0; y: parent.my; width: Math.max(0, parent.mx); height: Math.max(0, parent.mh); color: "#73000000" }
                Rectangle { x: parent.mx + parent.mw; y: parent.my; width: Math.max(0, parent.width - parent.mx - parent.mw); height: Math.max(0, parent.mh); color: "#73000000" }
            }

            Shape {
                visible: !item.words
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: item.words ? "transparent" : (item.isMask ? "#ffffff" : item.modelData.color)
                    strokeWidth: item.isMask ? 1.5 : (item.modelData.width > 0 ? item.modelData.width : 1)
                    fillColor: item.isLoupe ? "#18ffffff" : (Markup.isBox(item.modelData) && item.modelData.fill ? item.modelData.fill : "transparent")
                    capStyle: ShapePath.RoundCap
                    joinStyle: item.modelData.kind === "rect" ? ShapePath.MiterJoin : ShapePath.RoundJoin
                    PathSvg { path: item.words ? "" : Markup.outline(item.modelData) }
                }
                ShapePath {
                    strokeColor: "transparent"
                    fillColor: item.modelData.kind === "arrow" ? item.modelData.color : "transparent"
                    PathSvg { path: Markup.headPath(item.modelData) }
                }
            }
            Text {
                visible: item.words && sheet.view.editing !== item.index
                x: item.words ? item.modelData.x : 0
                y: item.words ? item.modelData.y : 0
                width: item.words ? item.modelData.w : 0
                text: item.words ? item.modelData.text : ""
                color: item.words ? item.modelData.color : "transparent"
                font.family: Theme.uiFont
                font.pixelSize: item.words ? item.modelData.size : 12
                wrapMode: Text.Wrap
                renderType: Text.CurveRendering
            }
        }
    }

    Text {
        id: measure
        visible: false
        font.family: Theme.uiFont
        wrapMode: Text.Wrap
    }

    // The words being typed: where their mark is, as it will be drawn.
    TextEdit {
        id: entry
        readonly property var mark: sheet.view.marks[sheet.view.editing] ?? null
        visible: mark !== null && mark.kind === "text"
        x: mark?.x ?? 0
        y: mark?.y ?? 0
        width: mark?.w ?? 0
        color: mark?.color ?? "transparent"
        font.family: Theme.uiFont
        font.pixelSize: mark?.size ?? 12
        wrapMode: TextEdit.Wrap
        renderType: TextEdit.CurveRendering
        selectByMouse: true
        selectionColor: Theme.accent.highlight
        selectedTextColor: color
        Keys.onEscapePressed: sheet.view.endEdit()
        onActiveFocusChanged: if (!activeFocus && visible) sheet.view.endEdit()
    }
}
