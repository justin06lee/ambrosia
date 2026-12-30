import QtQuick
import Ambrosia

// Text in the Ambrosia type scale, as the shell's Label.qml: `style` is one
// of Theme.text's styles (null for a moment while a label is built).
Text {
    property QtObject style: Theme.text.body
    readonly property int _opsz: font.pixelSize > 0 ? font.pixelSize : (style?.size ?? 13)
    readonly property int _baseWeight: style?.weight ?? 400

    font.family: Theme.uiFont
    font.pixelSize: style?.size ?? 13
    font.weight: _baseWeight
    font.letterSpacing: /[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]/.test(text) ? 0 : Theme.trackingFor(_opsz)
    font.variableAxes: Theme.axesFor(_opsz)
    color: Theme.color.label.primary
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
