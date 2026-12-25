// KoreanInputPrefsPane.qml — macOS 27.3 Golden Gate Korean Input Method Preferences pane
// Nib: KoreanIM.app/KIMPreferencesPane-win-400x132 (400x132)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string fontSize: "18"
    property string inputFormat: "Hanja"
    property string deleteBy: "Jaso"
    signal fontSizeClicked()
    signal inputFormatClicked()
    signal deleteByClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    component PopupRow: Item {
        id: row
        property string label: ""
        property string value: ""
        signal clicked()
        x: 0; width: 400; height: 24

        Text {
            x: 20; y: 0; width: 155; height: 24
            text: row.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 183.5; y: 0; width: 138.5; height: 24; radius: 6
            color: root.btnFill

            Text {
                x: 11; y: 0; width: parent.width - 28; height: parent.height
                text: row.value
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: root.ctrlInk
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }

            Canvas {
                id: kimChev
                x: parent.width - 20; y: 5; width: 14; height: 14
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlInk
                    ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                    ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                    ctx.stroke()
                }
                Connections { target: root; function onDarkChanged() { kimChev.requestPaint() } }
            }

            MouseArea { anchors.fill: parent; onClicked: row.clicked() }
        }
    }

    PopupRow { y: 20; label: "Font size:"; value: root.fontSize; onClicked: root.fontSizeClicked() }
    PopupRow { y: 54; label: "Input format:"; value: root.inputFormat; onClicked: root.inputFormatClicked() }
    PopupRow { y: 88; label: "Delete by:"; value: root.deleteBy; onClicked: root.deleteByClicked() }
}
