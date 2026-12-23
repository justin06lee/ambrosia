import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 738
    implicitHeight: 362
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int defaultAccuracy: 2
    property int derivativeAccuracy: 2
    property int besselAccuracy: 2
    property int specialAccuracy: 2
    property var integrationMethods: ["Romberg", "Simpson", "Trapezoidal"]
    property int integrationMethodIndex: 0
    property string rombergTolerance: "1e-20"
    property string rombergMaxIter: "20"
    property string rombergOrder: "5"
    property string otherSteps: "20"
    property var polarRanges: ["-\u03c0 ... \u03c0", "0 ... 2\u03c0"]
    property int polarRangeIndex: 0
    property var trigModes: ["Gradians", "Radians", "Degrees"]
    property int trigModeIndex: 0
    property string miscMaxIter: "100"

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color divCol: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color popBg: dark ? "#353333" : "#ebebeb"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color trackLeft: dark ? "#565454" : "#c5c5c5"
    readonly property color trackRight: dark ? "#393838" : "#e6e6e6"
    readonly property color tickCol: dark ? "#5a5959" : "#bdbdbd"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Vertical divider
    Rectangle {
        x: 342.5
        y: 12
        width: 1
        height: 184
        color: root.divCol
    }

    // Horizontal divider
    Rectangle {
        x: 12
        y: 203.5
        width: 713.5
        height: 1
        color: root.divCol
    }

    // === Top-Left: Numerical Accuracy ===
    Text {
        x: 20; y: 20
        text: "Numerical Accuracy"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Repeater {
        model: [
            { label: "Default:",           prop: "defaultAccuracy" },
            { label: "Derivative:",        prop: "derivativeAccuracy" },
            { label: "Bessel Functions:",  prop: "besselAccuracy" },
            { label: "Special Functions:", prop: "specialAccuracy" }
        ]

        Item {
            id: accRow
            x: 20
            y: 44 + index * 26
            width: 306
            height: 22

            readonly property int lvl: root[modelData.prop]
            readonly property real knobX: 126.5 + 4.5 + lvl * 23.75 - 5

            Text {
                x: 0; y: 0; width: 120; horizontalAlignment: Text.AlignRight
                text: modelData.label
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.QtRendering
            }

            // Track (pane x=146.5, w=175 -> row x=126.5)
            Rectangle {
                x: 126.5; y: 8; width: 175; height: 4; radius: 2
                color: root.trackRight
            }
            Rectangle {
                x: 126.5; y: 8; width: Math.max(4, (accRow.knobX - 126.5) + 5); height: 4; radius: 2
                color: root.trackLeft
            }

            // 8 ticks across track
            Repeater {
                model: 8
                Rectangle {
                    x: 130 + Math.round(index * 23.75)
                    y: 14
                    width: 2; height: 2; radius: 1
                    color: root.tickCol
                }
            }

            // Vertical pill knob (10x18, r=5)
            Rectangle {
                x: Math.round(accRow.knobX)
                y: 1
                width: 10; height: 18; radius: 5
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#d4d4d4"
            }

            MouseArea {
                x: 126; y: 0; width: 176; height: 22
                cursorShape: Qt.PointingHandCursor
                function setFromX(mx) {
                    var idx = Math.max(0, Math.min(7, Math.round((mx - 4.5) / 23.75)))
                    root[modelData.prop] = idx
                }
                onPressed: function(mouse) { setFromX(mouse.x) }
                onPositionChanged: function(mouse) { if (pressed) setFromX(mouse.x) }
            }
        }
    }

    Text {
        x: 146; y: 146
        text: "Normal"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Text {
        x: 299; y: 146
        text: "High"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // === Top-Right: Integration ===
    Text {
        x: 357; y: 20
        text: "Integration"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Text {
        x: 380; y: 45; width: 116; horizontalAlignment: Text.AlignRight
        text: "Default Method:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 503; y: 40; width: 200; height: 24; radius: 6; color: root.popBg
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.integrationMethods[root.integrationMethodIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        Canvas {
            id: chevMethod
            x: 179; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.integrationMethodIndex = (root.integrationMethodIndex + 1) % root.integrationMethods.length
        }
    }

    Text {
        x: 503; y: 69; width: 215
        text: "Note that only the Romberg method can\nevaluate improper integrals."
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10
        lineHeightMode: Text.FixedHeight; lineHeight: 13
        renderType: Text.QtRendering
    }

    Text {
        x: 367; y: 103
        text: "Romberg Method"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        renderType: Text.QtRendering
    }
    Text {
        x: 575; y: 103
        text: "Other Methods"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    // Tolerance
    Text {
        x: 365; y: 125; width: 109; horizontalAlignment: Text.AlignRight
        text: "Tolerance:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 480; y: 119; width: 76; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.rombergTolerance; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 12; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.rombergTolerance = text
        }
    }

    // Max. # of Iterations (Romberg)
    Text {
        x: 365; y: 153; width: 109; horizontalAlignment: Text.AlignRight
        text: "Max. # of Iterations:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 480; y: 147; width: 47; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.rombergMaxIter; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 12; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.rombergMaxIter = text
        }
    }

    // Order
    Text {
        x: 365; y: 181; width: 109; horizontalAlignment: Text.AlignRight
        text: "Order:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 480; y: 175; width: 47; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.rombergOrder; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 12; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.rombergOrder = text
        }
    }

    // Other Methods: Number of Steps
    Text {
        x: 565; y: 125; width: 101; horizontalAlignment: Text.AlignRight
        text: "Number of Steps:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 672; y: 119; width: 46; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.otherSteps; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 12; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.otherSteps = text
        }
    }

    // === Bottom: Miscellaneous ===
    Text {
        x: 20; y: 215
        text: "Miscellaneous"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Text {
        x: 20; y: 240; width: 144; horizontalAlignment: Text.AlignRight
        text: "Polar Angular Range:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 170; y: 235; width: 106; height: 24; radius: 6; color: root.popBg
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.polarRanges[root.polarRangeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        Canvas {
            id: chevPolar
            x: 85; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.polarRangeIndex = (root.polarRangeIndex + 1) % root.polarRanges.length
        }
    }

    Text {
        x: 170; y: 266; width: 220
        text: "Range of the function atan2() and of\nthe polar angular variable (\u0398)"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10
        lineHeightMode: Text.FixedHeight; lineHeight: 13
        renderType: Text.QtRendering
    }

    Text {
        x: 350; y: 240; width: 147; horizontalAlignment: Text.AlignRight
        text: "Trigonometric Mode:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 503; y: 235; width: 102; height: 24; radius: 6; color: root.popBg
        Text {
            x: 12; anchors.verticalCenter: parent.verticalCenter
            text: root.trigModes[root.trigModeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        Canvas {
            id: chevTrig
            x: 81; y: 4; width: 16; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.trigModeIndex = (root.trigModeIndex + 1) % root.trigModes.length
        }
    }

    Text {
        x: 20; y: 304; width: 144; horizontalAlignment: Text.AlignRight
        text: "Max. # of Iterations:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 169; y: 298; width: 50; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.miscMaxIter; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; clip: true
            renderType: Text.QtRendering
            onTextEdited: root.miscMaxIter = text
        }
    }
    Text {
        x: 170; y: 330
        text: "For the evaluation of special functions"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10
        renderType: Text.QtRendering
    }

    onDkChanged: {
        chevMethod.requestPaint()
        chevPolar.requestPaint()
        chevTrig.requestPaint()
    }
}
