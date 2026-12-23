import QtQuick
import Ambrosia

// Grapher Advanced preferences pane, pixel-matched to macOS 27.3
// Grapher.app Preferences.nib (737×362 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 737
    implicitHeight: 362
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property real defaultAcc: 4.0 / 14.0
    property real derivAcc: 2.0 / 7.0
    property real besselAcc: 20.0 / 70.0
    property real specialAcc: 2.0 / 7.0

    property int methodIndex: 0
    readonly property var methods: ["Romberg", "Trapezoidal", "Simpson's Rule", "Boole's Rule"]
    property string tolerance: "1e-20"
    onToleranceChanged: if (toleranceField.text !== tolerance) toleranceField.text = tolerance
    property string rombergMaxIter: "20"
    onRombergMaxIterChanged: if (rombergMaxIterField.text !== rombergMaxIter) rombergMaxIterField.text = rombergMaxIter
    property string rombergOrder: "5"
    onRombergOrderChanged: if (rombergOrderField.text !== rombergOrder) rombergOrderField.text = rombergOrder
    property string otherSteps: "20"
    onOtherStepsChanged: if (otherStepsField.text !== otherSteps) otherStepsField.text = otherSteps

    property int polarRangeIndex: 0
    readonly property var polarRanges: ["-π … π", "0 … 2π"]
    property int trigModeIndex: 0
    readonly property var trigModes: ["Gradians", "Degrees", "Radians"]
    property string specialMaxIter: "100"
    onSpecialMaxIterChanged: if (specialMaxIterInput.text !== specialMaxIter) specialMaxIterInput.text = specialMaxIter

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color slLeft: dark ? "#565454" : "#c5c5c5"
    readonly property color slRight: dark ? "#393838" : "#e6e6e6"
    readonly property color slTick: dark ? "#5a5959" : "#bdbdbd"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBdr: dark ? "#383636" : "#d9d9d9"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    component WinSlider: Item {
        property real fraction: 2.0 / 7.0
        property int tickCount: 8
        width: 176; height: 18

        readonly property real knobX: Math.round((width - 10) * fraction * 2) / 2

        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.slRight
            Rectangle {
                x: 0; y: 0; width: Math.min(parent.width, knobX + 5); height: 4; radius: 2
                color: root.slLeft
            }
        }
        Repeater {
            model: parent.tickCount
            Rectangle {
                x: 4.5 + index * ((176 - 10) / (parent.tickCount - 1))
                y: 14.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.slTick
            }
        }
        Rectangle {
            x: parent.knobX; y: 0; width: 10; height: 18; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }
    }

    component WinPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 7
        color: ma.pressed ? root.popPressed : root.popFill
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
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

    component SmallField: Rectangle {
        property alias text: inp.text
        height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBdr
        TextInput {
            id: inp
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
        }
    }

    // Top-left: Numerical Accuracy
    Text { x: 20; y: 20; height: 16; text: "Numerical Accuracy"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }

    Text { x: 49; y: 44; width: 91; height: 13; horizontalAlignment: Text.AlignRight; text: "Default:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    WinSlider { x: 146; y: 45; fraction: root.defaultAcc }

    Text { x: 49; y: 70; width: 91; height: 13; horizontalAlignment: Text.AlignRight; text: "Derivative:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    WinSlider { x: 146; y: 71; fraction: root.derivAcc }

    Text { x: 49; y: 96; width: 91; height: 13; horizontalAlignment: Text.AlignRight; text: "Bessel Functions:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    WinSlider { x: 146; y: 97; fraction: root.besselAcc }

    Text { x: 49; y: 122; width: 91; height: 13; horizontalAlignment: Text.AlignRight; text: "Special Functions:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    WinSlider { x: 146; y: 123; fraction: root.specialAcc }

    Text { x: 146; y: 145; height: 13; text: "Normal"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
    Text { x: 295.5; y: 145; width: 26.5; height: 13; horizontalAlignment: Text.AlignRight; text: "High"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }

    // Vertical separator (342.5,12 1×184)
    Rectangle { x: 342.5; y: 12; width: 1; height: 184; color: root.sepColor }

    // Top-right: Integration
    Text { x: 357; y: 20; height: 16; text: "Integration"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }

    Text { x: 398; y: 44; width: 99.5; height: 16; horizontalAlignment: Text.AlignRight; text: "Default Method:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    WinPopup { x: 503.5; y: 40; width: 200; label: root.methods[root.methodIndex]; onClicked: root.methodIndex = (root.methodIndex + 1) % root.methods.length }
    Text { x: 503.5; y: 68; width: 204; height: 26; wrapMode: Text.WordWrap; text: "Note that only the Romberg method can evaluate improper integrals."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10 }

    Text { x: 367; y: 102; height: 14; text: "Romberg Method"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 367; y: 124; width: 107; height: 14; horizontalAlignment: Text.AlignRight; text: "Tolerance:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: toleranceField; x: 480; y: 119; width: 76; text: root.tolerance; onTextChanged: root.tolerance = text }

    Text { x: 367; y: 152; width: 107; height: 14; horizontalAlignment: Text.AlignRight; text: "Max. # of Iterations:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: rombergMaxIterField; x: 480; y: 147; width: 47; text: root.rombergMaxIter; onTextChanged: root.rombergMaxIter = text }

    Text { x: 367; y: 180; width: 107; height: 14; horizontalAlignment: Text.AlignRight; text: "Order:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: rombergOrderField; x: 480; y: 175; width: 47; text: root.rombergOrder; onTextChanged: root.rombergOrder = text }

    Text { x: 575; y: 102; height: 14; text: "Other Methods"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 573; y: 124; width: 94.5; height: 14; horizontalAlignment: Text.AlignRight; text: "Number of Steps:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallField { id: otherStepsField; x: 672.5; y: 119; width: 46; text: root.otherSteps; onTextChanged: root.otherSteps = text }

    // Horizontal separator (12,203.5 713.5×1)
    Rectangle { x: 12; y: 203.5; width: 713.5; height: 1; color: root.sepColor }

    // Bottom: Miscellaneous
    Text { x: 20; y: 215; height: 16; text: "Miscellaneous"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }

    Text { x: 35.5; y: 239; width: 129; height: 16; horizontalAlignment: Text.AlignRight; text: "Polar Angular Range:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    WinPopup { x: 170.5; y: 235; width: 106; label: root.polarRanges[root.polarRangeIndex]; onClicked: root.polarRangeIndex = (root.polarRangeIndex + 1) % root.polarRanges.length }
    Text { x: 170.5; y: 265; width: 190; height: 26; wrapMode: Text.WordWrap; text: "Range of the function atan2() and of the polar angular variable (ϴ)"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10 }

    Text { x: 369.5; y: 239; width: 128; height: 16; horizontalAlignment: Text.AlignRight; text: "Trigonometric Mode:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    WinPopup { x: 503.5; y: 235; width: 101.5; label: root.trigModes[root.trigModeIndex]; onClicked: root.trigModeIndex = (root.trigModeIndex + 1) % root.trigModes.length }

    Text { x: 41.5; y: 303; width: 123; height: 16; horizontalAlignment: Text.AlignRight; text: "Max. # of Iterations:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 169.5; y: 298; width: 50; height: 26; radius: 7
        color: root.fieldBg; border.width: 1; border.color: root.fieldBdr
        TextInput {
            id: specialMaxIterInput
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.specialMaxIter; onTextChanged: root.specialMaxIter = text
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }
    Text { x: 170.5; y: 329; width: 192; height: 13; text: "For the evaluation of special functions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }
}
