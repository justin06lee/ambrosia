import QtQuick
import Ambrosia

// Preview Inspector PDF/Image crop & size metrics tab, pixel-matched to
// macOS 27.3 Preview's PVInspectorPDFMetrics.nib (320×193 pt).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 193
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool matchNib: false
    property string unitsLabel: "No Value"
    property real unitsWidth: 86.5
    property string mediaBoxText: "-"
    property string cropBoxText: "-"
    property string leftText: ""
    onLeftTextChanged: if (leftInput.text !== leftText) leftInput.text = leftText
    property string topText: ""
    onTopTextChanged: if (topInput.text !== topText) topInput.text = topText
    property string widthText: ""
    onWidthTextChanged: if (widthInput.text !== widthText) widthInput.text = widthText
    property string heightText: ""
    onHeightTextChanged: if (heightInput.text !== heightText) heightInput.text = heightText

    signal unitsClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color divCol: dark ? "#474646" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderInk: dark ? "#6d6d6d" : "#b8b8b8"

    Text { x: 10; y: 5.5; text: "Size"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Text { x: 10; y: 27.5; text: "Units:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    // Small Units popup (x=76, y=21, w=86.5, h=20, r=5)
    Rectangle {
        x: 76; y: 21; width: root.unitsWidth; height: 20; radius: 5
        color: root.ctrlFill

        Text {
            x: 10; y: 0; width: parent.width - 28; height: 20
            text: root.unitsLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 17; y: 3.5; width: 11; height: 13
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 4.9); ctx.lineTo(5.5, 2.4); ctx.lineTo(8.0, 4.9)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 8.1); ctx.lineTo(5.5, 10.6); ctx.lineTo(8.0, 8.1)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unitsClicked()
        }
    }

    Text { x: 10; y: 50.5; text: "Media Box:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Text { x: 76; y: 50.5; width: 155; text: root.mediaBoxText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; elide: Text.ElideRight }

    Text { x: 10; y: 72.5; text: "Crop Box:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Text { x: 76; y: 72.5; width: 155; text: root.cropBoxText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; elide: Text.ElideRight }

    // Horizontal divider (x=6, y=101.5, w=width-12, h=1)
    Rectangle { x: 6; y: 101.5; width: root.width - 12; height: 1; color: root.divCol }

    Text { x: 11; y: 109.5; text: "Selection"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Text { x: 11; y: 135.5; text: "Left:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Rectangle {
        x: 42; y: 130; width: 50; height: 24; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { visible: root.leftText.length === 0; x: 7; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "0"; color: root.placeholderInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        TextInput { id: leftInput; anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 4; text: root.leftText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.leftText = text }
    }

    Text { x: 11; y: 165; text: "Top:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Rectangle {
        x: 42; y: 159; width: 50; height: 24; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { visible: root.topText.length === 0; x: 7; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "0"; color: root.placeholderInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        TextInput { id: topInput; anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 4; text: root.topText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.topText = text }
    }

    Text { x: 125; y: 134.5; text: "Width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Rectangle {
        x: 170.5; y: 129; width: 50; height: 24; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { visible: root.widthText.length === 0; x: 7; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "0"; color: root.placeholderInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        TextInput { id: widthInput; anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 4; text: root.widthText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.widthText = text }
    }

    Text { x: 125; y: 164.5; text: "Height:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Rectangle {
        x: 170.5; y: 159; width: 50; height: 24; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { visible: root.heightText.length === 0; x: 7; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: "0"; color: root.placeholderInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        TextInput { id: heightInput; anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 4; text: root.heightText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.heightText = text }
    }
}
