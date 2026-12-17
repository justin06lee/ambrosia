import QtQuick
import Ambrosia

// Preview Inspector PDF/Image crop & size metrics tab, pixel-matched to
// macOS 26 Preview's PVInspectorPDFMetrics.nib (239.5×193 pt).
Rectangle {
    id: root

    implicitWidth: 239.5
    implicitHeight: 193
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string unitsLabel: "No Value"
    property string mediaBoxText: "-"
    property string cropBoxText: "-"
    property string leftText: ""
    property string topText: ""
    property string widthText: ""
    property string heightText: ""

    signal unitsClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color divCol: Theme.dark ? "#424242" : "#e2e2e2"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3a3a3a" : "#d8d8d8"

    Text { x: 10; y: 4; text: "Size"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold }

    Text { x: 10; y: 26; text: "Units:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }

    // Small Units popup (x=76, y=21, w=86.5, h=20, r=5)
    Rectangle {
        x: 76; y: 21; width: 86.5; height: 20; radius: 5
        color: root.ctrlFill

        Text {
            x: 10; y: 0; width: 58; height: 20
            text: root.unitsLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 17; y: 3.5; width: 11; height: 13
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 4.8); ctx.lineTo(5.5, 2.1); ctx.lineTo(8.2, 4.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 8.2); ctx.lineTo(5.5, 10.9); ctx.lineTo(8.2, 8.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unitsClicked()
        }
    }

    Text { x: 10; y: 50; text: "Media Box:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 76; y: 50; width: 155; text: root.mediaBoxText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; elide: Text.ElideRight }

    Text { x: 10; y: 72; text: "Crop Box:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 76; y: 72; width: 155; text: root.cropBoxText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; elide: Text.ElideRight }

    // Horizontal divider (x=6, y=101.5, w=227.5, h=1)
    Rectangle { x: 6; y: 101.5; width: 227.5; height: 1; color: root.divCol }

    Text { x: 11; y: 108; text: "Selection"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold }

    Text { x: 11; y: 135; text: "Left:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
    Rectangle {
        x: 42; y: 130; width: 50; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.margins: 4; text: root.leftText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.leftText = text }
    }

    Text { x: 11; y: 164; text: "Top:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
    Rectangle {
        x: 42; y: 159; width: 50; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.margins: 4; text: root.topText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.topText = text }
    }

    Text { x: 125; y: 134; text: "Width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
    Rectangle {
        x: 170.5; y: 129; width: 50; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.margins: 4; text: root.widthText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.widthText = text }
    }

    Text { x: 125; y: 164; text: "Height:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
    Rectangle {
        x: 170.5; y: 159; width: 50; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.margins: 4; text: root.heightText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; verticalAlignment: TextInput.AlignVCenter; onTextChanged: root.heightText = text }
    }
}
