import QtQuick
import Ambrosia

// Text in the Ambrosia type scale, as the shell's Label.qml: `style` is one
// of Theme.text's styles (null for a moment while a label is built).
Text {
    property QtObject style: Theme.text.body
    property int weight: style?.weight ?? 400
    readonly property int _opsz: font.pixelSize > 0 ? font.pixelSize : (style?.size ?? 13)

    font.family: Theme.uiFont
    font.pixelSize: style?.size ?? 13
    font.weight: weight
    font.letterSpacing: Theme.trackingFor(_opsz)
    font.variableAxes: Theme.axesFor(_opsz, undefined, weight)
    color: Theme.color.label.primary
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
