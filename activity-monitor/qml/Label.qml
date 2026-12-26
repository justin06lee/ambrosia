import QtQuick
import Ambrosia

// Text in the Ambrosia type scale, as the shell's Label.qml: `style` is one
// of Theme.text's styles (null for a moment while a label is built).
Text {
    property QtObject style: Theme.text.body
    readonly property int _opsz: font.pixelSize > 0 ? font.pixelSize : (style?.size ?? 13)

    font.family: Theme.uiFont
    font.pixelSize: style?.size ?? 13
    font.weight: style?.weight ?? 400
    font.letterSpacing: Theme.trackingFor(_opsz)
    font.variableAxes: Theme.axesFor(_opsz, undefined, style?.weight ?? 400)
    color: Theme.color.label.primary
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
