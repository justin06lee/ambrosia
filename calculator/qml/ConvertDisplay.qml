import QtQuick
import QtQuick.Shapes
import Ambrosia
import Calculator
import "calc.mjs" as Calc
import "rpn.mjs" as Rpn
import "units.mjs" as Units

// The display while View ▸ Convert is on, measured from macOS 27's
// Calculator (2026-12-03): two lines of figures 62 apart with a rule
// between them from 33 to the right margin, each line's unit small and
// gray under its right end with a chip that opens the units (UnitPicker),
// and two orange arrows at the rule's left that move the typing to the
// other line. The line typed into is white and shows the sum as the keys
// write it; the other is gray and says what the sum comes to in its own
// unit, as it stands (1,234.5 + 1 in kilograms is already 2,723.81124929
// pounds). The window is 53 taller for it.
Item {
    id: view

    // The window: `sum`, `shown`, `look`, `unitTop`, `unitBottom`,
    // `inputBelow`, `pickUnit(below, item)`.
    required property var window
    readonly property string typedUnit: window.inputBelow ? window.unitBottom : window.unitTop
    readonly property string otherUnit: window.inputBelow ? window.unitTop : window.unitBottom
    readonly property real currentNum: window.rpn ? Rpn.topValue(window.sum) : Calc.valueNow(window.sum)
    readonly property real other: Units.converted(currentNum, typedUnit, otherUnit, App.rates)
    readonly property string typedText: {
        const raw = window.rpn
            ? (window.stackRows.length > 0 ? window.stackRows[window.stackRows.length - 1] : "0")
            : window.shown.main;
        return raw === "Not a number" ? qsTr("Not a number") : raw;
    }
    readonly property string otherText: {
        if (!Number.isFinite(other))
            return "—";
        const said = Units.unitOf(otherUnit)?.currency ? Calc.money(other) : Calc.format(other, window.places);
        if (said === "Not a number")
            return qsTr("Not a number");
        return window.grouped ? said : Calc.ungrouped(said);
    }

    height: 180

    component Line: Item {
        id: line
        // The lower of the two.
        property bool below: false
        readonly property bool typedInto: view.window.inputBelow === below
        readonly property string unit: below ? view.window.unitBottom : view.window.unitTop
        // Where the picker's arrow points: the middle of the figures.
        property alias anchor: middle

        width: view.width
        height: 62

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 33
            anchors.right: parent.right
            anchors.rightMargin: 10
            height: 40
            y: 38 - height
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignBottom
            text: line.typedInto ? view.typedText : view.otherText
            color: line.typedInto ? "#e8e7e6" : "#a6a5a4"
            font.family: Theme.uiFont
            font.pixelSize: 30
            font.weight: 400
            font.letterSpacing: -0.9
            font.variableAxes: ({ "opsz": 30, "wght": 470 })
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 11
            renderType: Text.NativeRendering
        }
        Item {
            id: middle
            anchors.horizontalCenter: unitButton.horizontalCenter
            y: 18.5
            width: 1
            height: 1
        }
        // The unit's sign and the chip beside it: one button.
        Item {
            id: unitButton
            anchors.right: parent.right
            anchors.rightMargin: 11.5
            y: 34.5
            width: sign.implicitWidth + 5.5 + 11.5
            height: 13
            Accessible.role: Accessible.Button
            Accessible.name: (line.typedInto ? qsTr("Input Unit: %1") : qsTr("Result Unit: %1")).arg(Units.unitOf(line.unit)?.name ?? "")

            Text {
                id: sign
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: Units.unitOf(line.unit)?.symbol ?? ""
                color: "#858381"
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: 500
                font.variableAxes: ({ "opsz": 10 })
                renderType: Text.NativeRendering
            }
            Rectangle {
                anchors.right: parent.right
                y: 0
                width: 11.5
                height: 12.5
                radius: 3
                color: unitArea.pressed ? "#858584" : "#6d6b69"
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: "white"
                        strokeWidth: 1.2
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M3.6 5 5.75 2.9 7.9 5M3.6 7.6 5.75 9.7 7.9 7.6" }
                    }
                }
            }
            MouseArea {
                id: unitArea
                anchors.fill: parent
                anchors.margins: -4
                onClicked: view.window.pickUnit(line.below, middle)
            }
        }
    }

    Line { y: 64 }
    Line { y: 126.5; below: true }

    // The rule between the lines.
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 33
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 122
        height: 1
        color: "#464442"
    }
    // Swap Units: the typing moves to the other line, its number with it.
    Item {
        anchors.left: parent.left
        anchors.leftMargin: 2
        y: 108
        width: 34
        height: 30
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Swap Units")

        Shape {
            anchors.centerIn: parent
            width: 15
            height: 13
            opacity: swapArea.pressed ? 0.6 : 1
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#ff9300"
                strokeWidth: 1.5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                // One arrow up, one down.
                PathSvg { path: "M3.75 12.3V0.9M0.4 4.2 3.75 0.8 7.1 4.2M11.25 0.7V12.1M7.9 8.8 11.25 12.2 14.6 8.8" }
            }
        }
        MouseArea {
            id: swapArea
            anchors.fill: parent
            onClicked: view.window.inputBelow = !view.window.inputBelow
        }
    }
}
