import QtQuick
import Ambrosia

// Text in the Ambrosia type scale; `style` is one of Theme.text's styles.
Text {
    property QtObject style: Theme.text.body
    property int _opsz: style?.size ?? 13
    onFontChanged: function(f) {
        const sz = f.pixelSize > 0 ? f.pixelSize : (style?.size ?? 13);
        if (_opsz !== sz)
            _opsz = sz;
    }

    font.family: Theme.uiFont
    font.pixelSize: style.size
    font.weight: style.weight
    font.letterSpacing: Theme.trackingFor(_opsz)
    font.variableAxes: Theme.axesFor(_opsz)
    color: Theme.color.label.primary
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
