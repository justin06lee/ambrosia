import QtQuick
import Ambrosia

// Grapher Number Format sheet, pixel-matched to macOS 27.3
// Grapher.app NumberFormat.nib (302×486 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property int decimals: 10
    property bool removeTrailingZeros: false
    property string notationMode: "Scientific"
    property string useMode: "Never"
    property string exponentThreshold: "10"
    property bool superscriptExponent: false
    property bool displayAsPower: false
    property string sampleValue: "3.1415926"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color cardCtlFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardCtlPressed: dark ? "#4a4848" : "#d5d5d5"
    readonly property color stepperDiv: dark ? "#575555" : "#c4c4c4"
    readonly property color cardChkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardChkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color cardChkTick: dark ? "#e3e3e3" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color cardFieldBorder: dark ? "#3f3d3d" : "#d2d2d2"

    implicitWidth: 302
    implicitHeight: 486

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component CardCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled(bool value)
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.cardChkOn : root.cardChkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color tc: root.cardChkTick
                onTcChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = tc
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                parent.checked = !parent.checked
                parent.toggled(parent.checked)
            }
        }
    }

    component CardPopUp: Rectangle {
        property string currentText: ""
        property var items: []
        signal selected(string value)
        radius: 6
        color: ma.pressed ? root.cardCtlPressed : root.cardCtlFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: parent.currentText
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: Math.round((parent.height - 12) / 2); width: 10; height: 12
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.moveTo(2.5, 7.8); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.5, 7.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (parent.items.length > 0) {
                    var idx = parent.items.indexOf(parent.currentText)
                    var next = parent.items[(idx + 1) % parent.items.length]
                    parent.currentText = next
                    parent.selected(next)
                }
            }
        }
    }

    // Digits box
    Text { x: 20; y: 2; height: 16; text: "Digits"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 13; y: 16; width: 276; height: 67; radius: 10; color: root.cardFill }

    Text { x: 24; y: 30; width: 116; height: 14; text: "Number of Decimals:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 147; y: 26; width: 34; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.cardFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 5
            text: String(root.decimals)
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onEditingFinished: {
                var n = parseInt(text, 10)
                if (!isNaN(n)) root.decimals = Math.max(0, Math.min(16, n))
            }
        }
    }

    // Stepper (184.5,26 20×23 r=6)
    Rectangle {
        x: 184.5; y: 26; width: 20; height: 23; radius: 6
        color: root.cardCtlFill
        Rectangle { x: 2; y: 11; width: 16; height: 1; color: root.stepperDiv }
        Canvas {
            anchors.fill: parent
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.0); ctx.lineTo(10.0, 4.2); ctx.lineTo(13.8, 8.0)
                ctx.moveTo(6.2, 15.0); ctx.lineTo(10.0, 18.8); ctx.lineTo(13.8, 15.0)
                ctx.stroke()
            }
        }
        MouseArea { x: 0; y: 0; width: 20; height: 11.5; cursorShape: Qt.PointingHandCursor; onClicked: root.decimals = Math.min(16, root.decimals + 1) }
        MouseArea { x: 0; y: 11.5; width: 20; height: 11.5; cursorShape: Qt.PointingHandCursor; onClicked: root.decimals = Math.max(0, root.decimals - 1) }
    }

    CardCheck { x: 29; y: 55; width: 140; label: "Remove Trailing Zeros"; checked: root.removeTrailingZeros; onToggled: function(v) { root.removeTrailingZeros = v } }

    // Notation box
    Text { x: 20; y: 94; height: 16; text: "Notation"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 13; y: 108; width: 276; height: 76; radius: 10; color: root.cardFill }

    Text { x: 22; y: 120; width: 54; height: 14; text: "Notation:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    CardPopUp { x: 79.5; y: 119; width: 128; height: 20; currentText: root.notationMode; items: ["Scientific", "Engineering"]; onSelected: function(v) { root.notationMode = v } }

    Text { x: 22; y: 153; width: 54; height: 14; text: "Use:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    CardPopUp { x: 79.5; y: 149.5; width: 128; height: 20; currentText: root.useMode; items: ["Never", "From:", "Always"]; onSelected: function(v) { root.useMode = v } }

    Text { x: 213.5; y: 152; width: 16; height: 14; text: "10"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 230.5; y: 144; width: 11; height: 10; text: "±"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 240.5; y: 139; width: 24; height: 20; radius: 5
        color: root.fieldBg
        border.width: 1
        border.color: root.cardFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3; anchors.rightMargin: 4
            text: root.exponentThreshold
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.exponentThreshold = text
        }
    }

    // Exponent box
    Text { x: 20; y: 195; height: 16; text: "Exponent"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 13; y: 209; width: 276; height: 59; radius: 10; color: root.cardFill }

    CardCheck { x: 29; y: 216; width: 140; label: "Superscript Exponent"; checked: root.superscriptExponent; onToggled: function(v) { root.superscriptExponent = v } }
    CardCheck { x: 29; y: 238; width: 160; label: "Display Number as Power"; checked: root.displayAsPower; onToggled: function(v) { root.displayAsPower = v } }

    // Sample box
    Text { x: 20; y: 279; height: 16; text: "Sample"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 13; y: 293; width: 276; height: 126; radius: 10; color: root.cardFill }

    Text { x: 24; y: 309; width: 38; height: 14; text: "Value:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 64.5; y: 302; width: 211.5; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.cardFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.sampleValue
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.sampleValue = text
        }
    }
}
