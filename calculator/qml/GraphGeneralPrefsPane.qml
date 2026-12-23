import QtQuick
import Ambrosia

// Grapher General preferences pane, pixel-matched to macOS 27.3
// Grapher.app Preferences.nib (724×249 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 724
    implicitHeight: 249
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property int lengthUnitIndex: 0
    readonly property var lengthUnits: ["inch", "cm", "mm", "pt"]
    property string adjustMargins: "100%"
    onAdjustMarginsChanged: if (adjustMarginsField.text !== adjustMargins) adjustMarginsField.text = adjustMargins
    property string zoomFactor: "100%"
    onZoomFactorChanged: if (zoomFactorField.text !== zoomFactor) zoomFactorField.text = zoomFactor
    property string tiffResolution: "360"
    onTiffResolutionChanged: if (tiffResolutionField.text !== tiffResolution) tiffResolutionField.text = tiffResolution
    property int docUndoIndex: 0
    property int eqUndoIndex: 0
    readonly property var undoLimits: ["No Limit", "10", "25", "50", "100"]
    property bool autoDisplaySyntaxError: false
    property bool markSelectedCurves: false
    property string warningGraphCount: ""
    onWarningGraphCountChanged: if (warningGraphCountField.text !== warningGraphCount) warningGraphCountField.text = warningGraphCount

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color popFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color popPressed: dark ? "#484646" : "#d5d5d5"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color chkMark: dark ? "#e3e3e3" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"

    component CardPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 7
        color: ma.pressed ? root.popPressed : root.popFill
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
        }
        Canvas {
            x: parent.width - 20; y: 5; width: 14; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component CardField: Rectangle {
        property alias text: inp.text
        property int hAlign: TextInput.AlignRight
        height: 26; radius: 7
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: inp
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            horizontalAlignment: parent.hAlign
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
        }
    }

    // 1. Document box (20,22 294×100)
    Text { x: 31.5; y: 8; height: 16; text: "Document"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 20; y: 22; width: 294; height: 100; radius: 10; color: root.boxBg

        Text { x: 12; y: 14; width: 118; height: 16; horizontalAlignment: Text.AlignRight; text: "Default length unit:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardPopup { x: 136; y: 10; width: 82; label: root.lengthUnits[root.lengthUnitIndex]; onClicked: root.lengthUnitIndex = (root.lengthUnitIndex + 1) % root.lengthUnits.length }

        Text { x: 34; y: 42; width: 96; height: 16; horizontalAlignment: Text.AlignRight; text: "Adjust Margins:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardField { id: adjustMarginsField; x: 135; y: 37; width: 58; text: root.adjustMargins; onTextChanged: root.adjustMargins = text }

        Text { x: 47; y: 70; width: 83; height: 16; horizontalAlignment: Text.AlignRight; text: "Zoom Factor:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardField { id: zoomFactorField; x: 135; y: 65; width: 58; text: root.zoomFactor; onTextChanged: root.zoomFactor = text }
    }

    // 2. Levels of Undo box (332,22 372×83)
    Text { x: 343.5; y: 8; height: 16; text: "Levels of Undo"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 332; y: 22; width: 372; height: 83; radius: 10; color: root.boxBg

        Text { x: 43.5; y: 18; width: 68.5; height: 16; horizontalAlignment: Text.AlignRight; text: "Document:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardPopup { x: 118; y: 14; width: 98; label: root.undoLimits[root.docUndoIndex]; onClicked: root.docUndoIndex = (root.docUndoIndex + 1) % root.undoLimits.length }

        Text { x: 13.5; y: 46; width: 98.5; height: 16; horizontalAlignment: Text.AlignRight; text: "Equation Editor:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardPopup { x: 118; y: 43.5; width: 98; label: root.undoLimits[root.eqUndoIndex]; onClicked: root.eqUndoIndex = (root.eqUndoIndex + 1) % root.undoLimits.length }
    }

    // 3. Export box (20,144 294×85)
    Text { x: 31.5; y: 130; height: 16; text: "Export"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 20; y: 144; width: 294; height: 85; radius: 10; color: root.boxBg

        Text { x: 12; y: 14; width: 120; height: 16; horizontalAlignment: Text.AlignRight; text: "Resolution for TIFF:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardField { id: tiffResolutionField; x: 137; y: 9; width: 48; text: root.tiffResolution; onTextChanged: root.tiffResolution = text }
        Text { x: 190; y: 14; width: 24; height: 16; text: "dpi"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    }

    // 4. Interface box (332,127 372×102)
    Text { x: 343.5; y: 113; height: 16; text: "Interface"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 332; y: 127; width: 372; height: 102; radius: 10; color: root.boxBg

        Rectangle {
            x: 14; y: 14; width: 16; height: 16; radius: 4
            color: root.autoDisplaySyntaxError ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent; visible: root.autoDisplaySyntaxError
                property color ink: root.chkMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.autoDisplaySyntaxError = !root.autoDisplaySyntaxError }
        }
        Text { x: 36; y: 14; height: 16; text: "Automatically display syntax error"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

        Rectangle {
            x: 14; y: 42; width: 16; height: 16; radius: 4
            color: root.markSelectedCurves ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent; visible: root.markSelectedCurves
                property color ink: root.chkMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.markSelectedCurves = !root.markSelectedCurves }
        }
        Text { x: 36; y: 42; height: 16; text: "Mark selected curves with handles"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

        Text { x: 14; y: 72; width: 252; height: 16; text: "Display warning when creating more than"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        CardField { id: warningGraphCountField; x: 269; y: 67; width: 42; hAlign: TextInput.AlignLeft; text: root.warningGraphCount; onTextChanged: root.warningGraphCount = text }
        Text { x: 316; y: 72; width: 46; height: 16; text: "graphs"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    }
}
