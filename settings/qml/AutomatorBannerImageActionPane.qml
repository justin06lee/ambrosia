import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string saveAsName: ""
    property bool useInputAsFilename: false
    property string saveWhere: ""
    property bool replaceExisting: false
    property string textStyle: "custom"
    property string typeface: "loading…"
    property color textColor: "#1537ff"
    property string fontSize: ""

    signal stepUp()
    signal stepDown()

    implicitWidth: 530
    implicitHeight: 316
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color placeholderText: root.dark ? "#8b8a8a" : "#767676"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color swatchRing: root.dark ? "#3557ff" : "#0017df"
    readonly property color stepRule: root.dark ? "#514f4f" : "#cbcbcb"
    readonly property color stepGlyph: root.dark ? "#a4a3a3" : "#767676"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component PopupBtn: Rectangle {
        property string label: ""
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    component CheckBoxRow: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    // Row 1: Save As
    Text {
        x: 8; y: 14; width: 57; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Save As:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 72; y: 9; width: 242; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            Text {
                x: 5; y: 0; width: parent.width - 10; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: "<enter image name here>.png"
                visible: root.saveAsName.length === 0
                color: root.placeholderText
                font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
            }
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: Text.AlignVCenter
                text: root.saveAsName; onTextEdited: root.saveAsName = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }
    CheckBoxRow { x: 325; y: 14; width: 195; checked: root.useInputAsFilename; label: "Use text input as image filename"; onToggled: root.useInputAsFilename = !root.useInputAsFilename }

    // Row 2: Where
    Text {
        x: 8; y: 43; width: 57; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Where:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 73; y: 40; width: 240; label: root.saveWhere }
    CheckBoxRow { x: 325; y: 43; width: 145; checked: root.replaceExisting; label: "Replacing existing file"; onToggled: root.replaceExisting = !root.replaceExisting }

    // Row 3: Text Style
    Text {
        x: 8; y: 71; width: 57; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Text Style:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 73; y: 68; width: 240; label: root.textStyle }

    // Row 4: Typeface
    Text {
        x: 8; y: 99; width: 57; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Typeface:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 73; y: 96; width: 240; label: root.typeface }

    // Row 5: Color + Size + Stepper
    Text {
        x: 8; y: 128; width: 57; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Color:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 73; y: 123.5; width: 44; height: 23; radius: 11.5
        color: root.checkOff
        Rectangle {
            x: 3; y: 3; width: 38; height: 17; radius: 8.5
            color: root.swatchRing
            Rectangle {
                x: 1; y: 1; width: 36; height: 15; radius: 7.5
                color: root.textColor
            }
        }
    }

    Text {
        x: 131; y: 128; width: 27.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Size:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 165.5; y: 123; width: 38; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: root.fontSize; onTextEdited: root.fontSize = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }
    Rectangle {
        x: 205.5; y: 125; width: 17; height: 20; radius: 5
        color: root.btnFill
        Rectangle { x: 3.5; y: 9.5; width: 10; height: 1; color: root.stepRule }
        Canvas {
            anchors.fill: parent
            property color ink: root.stepGlyph
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(5.8, 6.2); ctx.lineTo(8.5, 3.6); ctx.lineTo(11.2, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.8, 13.8); ctx.lineTo(8.5, 16.4); ctx.lineTo(11.2, 13.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: function(m) { if (m.y < height / 2) root.stepUp(); else root.stepDown() }
        }
    }

    // Bottom NSImageView preview frame bezel (macOS 27.3 NSImageFramePhoto groove)
    Item {
        x: 7; y: 163; width: 516; height: 146
        // Light outer 0.5pt hairline (y=163.5..308.5)
        Rectangle {
            visible: !root.dark
            x: 0.5; y: 0.5; width: 515; height: 145; radius: 5.5
            color: "transparent"
            border.width: 0.5
            border.color: "#f0f0f0"
        }
        // Outer 2pt bezel rim (y=164..308)
        Rectangle {
            x: 1; y: 1; width: 514; height: 144; radius: 5
            color: root.dark ? "#6a6969" : "#ffffff"
            // Inner recessed field (y=166..306)
            Rectangle {
                x: 2; y: 2; width: 510; height: 140; radius: 3
                color: root.dark ? "#2d2b2b" : "#f5f5f5"
                clip: true
                // Top recessed shadow ramp (y=166..169.5)
                Rectangle { x: 0; y: 0;   width: parent.width; height: 0.5; color: root.dark ? "#232121" : "#d3d3d3" }
                Rectangle { x: 0; y: 0.5; width: parent.width; height: 0.5; color: root.dark ? "#292828" : "#e6e6e6" }
                Rectangle { x: 0; y: 1.0; width: parent.width; height: 0.5; color: root.dark ? "#2b2929" : "#ebebeb" }
                Rectangle { x: 0; y: 1.5; width: parent.width; height: 0.5; color: root.dark ? "#2c2a2a" : "#efefef" }
                Rectangle { x: 0; y: 2.0; width: parent.width; height: 0.5; color: root.dark ? "#2c2a2a" : "#f1f1f1" }
                Rectangle { x: 0; y: 2.5; width: parent.width; height: 0.5; color: root.dark ? "#2c2a2a" : "#f3f3f3" }
                Rectangle { x: 0; y: 3.0; width: parent.width; height: 0.5; color: root.dark ? "#2c2b2b" : "#f4f4f4" }
                // Bottom recessed shadow ramp (y=304.5..306)
                Rectangle { x: 0; y: 138.5; width: parent.width; height: 0.5; color: root.dark ? "#2c2b2b" : "#f4f4f4" }
                Rectangle { x: 0; y: 139.0; width: parent.width; height: 0.5; color: root.dark ? "#2c2a2a" : "#f3f3f3" }
                Rectangle { x: 0; y: 139.5; width: parent.width; height: 0.5; color: root.dark ? "#252323" : "#e3e3e3" }
            }
        }
        // Inner preview canvas area (y=172.5..299.5)
        Rectangle {
            x: 0; y: 9.5; width: 516; height: 127
            color: root.groundColor
        }
    }
}
