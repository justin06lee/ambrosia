import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreAudioKit.framework AUGenericViewBoolParameterCell.nib (414x46)
// Audio Unit boolean checkbox parameter cell.
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 46
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string parameterName: "Label"
    property bool checked: true

    signal toggled(bool checked)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color checkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 0
        y: 7
        width: 414
        height: 16
        text: root.parameterName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    // 16x16 checkbox at (0, 30)
    Rectangle {
        x: 0
        y: 30
        width: 16
        height: 16
        radius: 4.5
        color: root.checked ? root.checkOn : root.checkOff

        Canvas {
            id: chkCanvas
            visible: root.checked
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.checkGlyph
                ctx.lineWidth = 1.9
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.3)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chkCanvas.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}
