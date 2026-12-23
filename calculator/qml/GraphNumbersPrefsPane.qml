import QtQuick
import Ambrosia

// Grapher Numbers preferences pane, pixel-matched to macOS 27.3
// Grapher.app Preferences.nib (738×284 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 738
    implicitHeight: 284
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property int decimals: 10
    property bool removeTrailingZeros: false
    property int notationIndex: 0
    readonly property var notations: ["Scientific", "Engineering", "Power of Ten"]
    property int useIndex: 0
    readonly property var useOptions: ["Never", "When >=", "Always"]
    property string thresholdExp: "10"
    onThresholdExpChanged: if (thresholdExpInput.text !== thresholdExp) thresholdExpInput.text = thresholdExp
    property int imagIndex: 0
    readonly property var imagSymbols: ["i", "j"]
    property bool imagAtEnd: false
    property string customValue: "3.1415926"
    onCustomValueChanged: if (customValueInput.text !== customValue) customValueInput.text = customValue
    property string exampleValue: "3.1415926"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color popFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color popPressed: dark ? "#484646" : "#d5d5d5"
    readonly property color stpDiv: dark ? "#575555" : "#c4c4c4"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color chkMark: dark ? "#e3e3e3" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color cardFieldBdr: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color winFieldBdr: dark ? "#383636" : "#d9d9d9"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    component SmallPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 20; radius: 5
        color: ma.pressed ? root.popPressed : root.popFill
        Text {
            x: 9; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11
        }
        Canvas {
            x: parent.width - 17; y: 4; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 4.5); ctx.lineTo(6.0, 2.0); ctx.lineTo(8.5, 4.5)
                ctx.moveTo(3.5, 7.5); ctx.lineTo(6.0, 10.0); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }
        MouseArea { id: ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component SmallCheck: Rectangle {
        property bool checked: false
        signal toggled()
        width: 14; height: 14; radius: 3.5
        color: checked ? root.chkOn : root.chkOff
        Canvas {
            anchors.fill: parent; visible: parent.checked
            property color ink: root.chkMark
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.3); ctx.lineTo(5.9, 10.1); ctx.lineTo(10.6, 4.0); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    // 1. Digits box (20,22 281×83)
    Text { x: 31.5; y: 8; height: 16; text: "Digits"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 20; y: 22; width: 281; height: 83; radius: 10; color: root.boxBg

        Text { x: 14; y: 14; width: 112; height: 14; text: "Number of Decimals:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

        // Decimals field (131,9 42×24)
        Rectangle {
            x: 131; y: 9; width: 42; height: 24; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.cardFieldBdr
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
                text: String(root.decimals)
                horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
            }
        }
        // Small stepper (178,11 17×20, r=5)
        Rectangle {
            x: 178; y: 11; width: 17; height: 20; radius: 5; color: root.popFill
            Rectangle { x: 1; y: 9.5; width: 15; height: 1; color: root.stpDiv }
            Canvas {
                anchors.fill: parent
                property color ink: root.ctrlInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(5.8, 6.2); ctx.lineTo(8.5, 3.6); ctx.lineTo(11.2, 6.2)
                    ctx.moveTo(5.8, 13.8); ctx.lineTo(8.5, 16.4); ctx.lineTo(11.2, 13.8)
                    ctx.stroke()
                }
            }
        }

        SmallCheck { x: 14; y: 49; checked: root.removeTrailingZeros; onToggled: root.removeTrailingZeros = !root.removeTrailingZeros }
        Text { x: 34; y: 49; height: 14; text: "Remove Trailing Zeros"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    }

    // 2. Notation box (20,127 281×73)
    Text { x: 31.5; y: 113; height: 16; text: "Notation"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 20; y: 127; width: 281; height: 73; radius: 10; color: root.boxBg

        Text { x: 14; y: 14; width: 52; height: 14; text: "Notation:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        SmallPopup { x: 68.5; y: 11; width: 128; label: root.notations[root.notationIndex]; onClicked: root.notationIndex = (root.notationIndex + 1) % root.notations.length }

        Text { x: 14; y: 45; width: 28; height: 14; text: "Use:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        SmallPopup { x: 68.5; y: 42; width: 128; label: root.useOptions[root.useIndex]; onClicked: root.useIndex = (root.useIndex + 1) % root.useOptions.length }

        Text { x: 204.5; y: 37.5; width: 16; height: 14; text: "10"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        Text { x: 221; y: 29.5; width: 11; height: 14; text: "±"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        Rectangle {
            x: 229; y: 24.5; width: 31; height: 24; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.cardFieldBdr
            TextInput {
                id: thresholdExpInput
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 5
                text: root.thresholdExp; onTextChanged: root.thresholdExp = text
                horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
            }
        }
    }

    // 3. Complex Number box (20,222 281×42)
    Text { x: 31.5; y: 208; height: 16; text: "Complex Number"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 20; y: 222; width: 281; height: 42; radius: 10; color: root.boxBg

        Text { x: 14; y: 14; width: 82; height: 14; text: "Imaginary Part:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        SmallPopup { x: 99.5; y: 11; width: 60; label: root.imagSymbols[root.imagIndex]; onClicked: root.imagIndex = (root.imagIndex + 1) % root.imagSymbols.length }
        SmallCheck { x: 169.5; y: 14; checked: root.imagAtEnd; onToggled: root.imagAtEnd = !root.imagAtEnd }
        Text { x: 189.5; y: 14; height: 14; text: "At End"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    }

    // Vertical separator (325.5,20 1×244)
    Rectangle { x: 325.5; y: 20; width: 1; height: 244; color: root.sepColor }

    // Right column: Examples
    Text { x: 350; y: 20; width: 66; height: 16; text: "Examples"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }

    Repeater {
        model: [44, 66, 88, 110]
        Text {
            x: 446.5; y: modelData; width: 64; height: 14
            text: root.exampleValue; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter
        }
    }

    Text { x: 362.5; y: 154; width: 78; height: 14; horizontalAlignment: Text.AlignRight; text: "Custom Value:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 445.5; y: 149; width: 273.5; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.winFieldBdr
        TextInput {
            id: customValueInput
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.customValue; onTextChanged: root.customValue = text
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; clip: true
        }
    }

    Text { x: 344; y: 180; width: 96.5; height: 14; horizontalAlignment: Text.AlignRight; text: "Displayed Output:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 446.5; y: 180; width: 64; height: 14; text: root.exampleValue; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Text { x: 389; y: 232; width: 51.5; height: 14; horizontalAlignment: Text.AlignRight; text: "Complex:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 446.5; y: 232; width: 64; height: 14; text: root.exampleValue; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
