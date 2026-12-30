import QtQuick
import Ambrosia

// Text in the Ambrosia type scale, as the shell's Label.qml: `style` is one
// of Theme.text's styles (null for a moment while a label is built).
Text {
    property QtObject style: Theme.text.body
    property int weight: style?.weight ?? 400
    readonly property int _opsz: style?.size ?? 13

    font.family: Theme.uiFont
    font.pixelSize: _opsz
    font.weight: weight
    font.letterSpacing: /[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]/.test(text) ? 0 : ((typeof Theme.trackingFor === "function") ? Theme.trackingFor(_opsz) : 0)
    font.variableAxes: (typeof Theme.axesFor === "function") ? Theme.axesFor(_opsz, Theme.dark, weight) : ({ "opsz": _opsz })
    color: Theme.color.label.primary
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
