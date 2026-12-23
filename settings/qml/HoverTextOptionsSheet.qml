// HoverTextOptionsSheet.qml — macOS 27.3 Accessibility Hover Text Options sheet
// Nib: AccessibilitySettingsExtension.appex/HoverTextOptions.nib (462x424)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 462
    implicitHeight: 424
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string textSizeValue: matchNib ? "" : "32"
    property string textFontValue: "Default"
    property string textEntryLocation: "None"
    property string activationModifier: matchNib ? "Item 1" : "Command"
    property bool triplePressLock: true
    property bool colorsExpanded: true
    property string textColorValue: matchNib ? "Item 1" : "White"
    property string insertionColorValue: matchNib ? "Item 1" : "White"
    property string backgroundColorValue: matchNib ? "Item 1" : "Black"
    property string borderColorValue: matchNib ? "Item 1" : "Gray"
    property string highlightColorValue: matchNib ? "Item 1" : "Blue"

    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color comboFill: dark ? "#171717" : "#ffffff"
    readonly property color comboBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnFill: dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color comboChevron: dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color discColor: dark ? "#808080" : "#bfbfbf"

    color: bgColor

    component PopUpControl: Rectangle {
        id: pop
        property string currentText: ""
        width: 198.5
        height: 24
        radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: pop.currentText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }

        Canvas {
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.3)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(7.8, 4.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.7)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(7.8, 7.7)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
        }
    }

    component DisclosureArrow: Canvas {
        width: 13
        height: 13
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.discColor
            ctx.lineWidth = 1.45
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.6, 2.3)
            ctx.lineTo(8.5, 6.2)
            ctx.lineTo(4.6, 10.1)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { parent.requestPaint() }
        }
    }

    // Row 1: Text size + NSComboBox
    Text {
        x: 148.5; y: 23; width: 61
        horizontalAlignment: Text.AlignRight
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Canvas {
        id: comboBox
        x: 214; y: 21; width: 99; height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Outer 1pt rounded box (px 429..624 = x 214.5..312.5, y 21..46.5)
            ctx.fillStyle = root.comboFill
            ctx.strokeStyle = root.comboBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(1.0, 0.5, 97.0, 25.0, 6.5, 6.5)
            ctx.fill()
            ctx.stroke()

            // Inner dropdown button pill (px 568..617 = x 284..309 -> local 70..95, y 25..43 -> local 4..22)
            ctx.fillStyle = root.comboBtnFill
            ctx.beginPath()
            ctx.roundedRect(70.0, 4.0, 25.0, 18.0, 4.5, 4.5)
            ctx.fill()

            // Down chevron centered inside inner pill
            ctx.strokeStyle = root.comboChevron
            ctx.lineWidth = 1.45
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(79.1, 11.4)
            ctx.lineTo(82.5, 14.8)
            ctx.lineTo(85.9, 11.4)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { comboBox.requestPaint() }
        }

        TextInput {
            x: 6; y: 5; width: 60; height: 16
            text: root.textSizeValue
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.textSizeValue = text
        }
    }

    // Row 2: Text font
    Text {
        x: 46; y: 58; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Text font:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 54; currentText: root.textFontValue }

    // Row 3: Text-entry location
    Text {
        x: 46; y: 90; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Text-entry location:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 86; currentText: root.textEntryLocation }

    // Row 4: Activation modifier
    Text {
        x: 46; y: 122; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Activation modifier:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 118; currentText: root.activationModifier }

    // Row 5: Activation lock checkbox
    Text {
        x: 113; y: 150; width: 96.5
        horizontalAlignment: Text.AlignRight
        text: "Activation lock:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Item {
        x: 215.5; y: 150; width: 193; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.triplePressLock ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent
                visible: root.triplePressLock
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkMark
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint() }
                    function onTriplePressLockChanged() { parent.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Triple-press modifier to lock"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.triplePressLock = !root.triplePressLock
        }
    }

    // Horizontal rule
    Rectangle {
        x: 20; y: 173.5; width: 422; height: 1
        color: root.ruleColor
    }

    // Upper Colors… disclosure row
    DisclosureArrow { x: 36; y: 184 }
    Text {
        x: 51; y: 182
        text: "Colors\u2026"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.controlTextColor
    }

    // Color popups
    Text {
        x: 46; y: 212; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Text color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 208; currentText: root.textColorValue }

    Text {
        x: 46; y: 244; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Insertion-point color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 240; currentText: root.insertionColorValue }

    Text {
        x: 46; y: 276; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Background color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 272; currentText: root.backgroundColorValue }

    Text {
        x: 46; y: 308; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Border color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 304; currentText: root.borderColorValue }

    Text {
        x: 46; y: 340; width: 163.5
        horizontalAlignment: Text.AlignRight
        text: "Element-highlight color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    PopUpControl { x: 215.5; y: 336; currentText: root.highlightColorValue }

    // Footer bar: lower Colors… disclosure + OK button
    DisclosureArrow { x: 30; y: 386.5 }
    Text {
        x: 43; y: 384
        text: "Colors\u2026"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.controlTextColor
    }

    Rectangle {
        x: 399.5; y: 380; width: 42.5; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
