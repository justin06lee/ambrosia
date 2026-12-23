// QuartzLightingPane.qml — Quartz Composer Lighting environment inspector pane
// Nib: QuartzComposer.framework/QCLightingUI-view-300x466 (300x466)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 466
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string lightCount: "1"
    property bool twoSideLighting: false
    property bool separateSpecular: false
    property string shadowOffset: "10.0"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winFieldBg: dark ? "#181818" : "#ffffff"
    readonly property color winFieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepTopBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepBotBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepDiv: dark ? "#514f4f" : "#cbcbcb"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#b0b0b0" : "#898989"
    readonly property color stepBotInk: dark ? "#b0b0b0" : "#898989"

    component WinCheck: Item {
        id: chk
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: chk.checked ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: chk.checked
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { tickCanvas.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 9.9)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 1
            text: chk.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: chk.toggled()
        }
    }

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Row 1: Number of Lights + field + stepper
    Text {
        x: 17; y: 22
        text: "Number of Lights"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 118; y: 19; width: 35; height: 21; radius: 5
        color: root.winFieldBg
        border.width: 1; border.color: root.winFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.lightCount
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: root.lightCount = text
        }
    }
    Item {
        x: 157; y: 20; width: 17; height: 20
        Canvas {
            id: lightStep
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { lightStep.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                const w = width, h = height, r = 5
                ctx.clearRect(0, 0, w, h)
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(w - r, 0); ctx.arcTo(w, 0, w, r, r)
                ctx.lineTo(w, h - r); ctx.arcTo(w, h, w - r, h, r)
                ctx.lineTo(r, h); ctx.arcTo(0, h, 0, h - r, r)
                ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r)
                ctx.closePath(); ctx.clip()
                ctx.fillStyle = root.stepTopBg; ctx.fillRect(0, 0, w, 10)
                ctx.fillStyle = root.stepBotBg; ctx.fillRect(0, 10, w, 10)
                ctx.fillStyle = root.stepDiv; ctx.fillRect(3.5, 9.5, 10, 1)
                ctx.restore()
                ctx.strokeStyle = root.chevronInk; ctx.lineWidth = 1.2
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.6, 7.0); ctx.lineTo(8.5, 4.3); ctx.lineTo(11.4, 7.0)
                ctx.stroke()
                ctx.strokeStyle = root.stepBotInk
                ctx.beginPath()
                ctx.moveTo(5.6, 13.0); ctx.lineTo(8.5, 15.7); ctx.lineTo(11.4, 13.0)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 10
            onClicked: {
                const v = parseInt(root.lightCount || "0", 10)
                root.lightCount = String((isNaN(v) ? 0 : v) + 1)
            }
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 10
            onClicked: {
                const v = parseInt(root.lightCount || "0", 10)
                if (!isNaN(v) && v > 0) root.lightCount = String(v - 1)
            }
        }
    }

    // Card 1: Lights hint (17, 50, 256x54)
    Rectangle {
        x: 17; y: 50; width: 256; height: 54; radius: 10
        color: root.cardBg
        Text {
            x: 13; y: 11; width: 226
            text: "Use the up and down buttons to change the number of lights in the environment."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Two Side Lighting + Card 2 (17, 134, 266x78)
    WinCheck {
        x: 17; y: 114; width: 170
        label: "Use Two Side Lighting"
        checked: root.twoSideLighting
        onToggled: root.twoSideLighting = !root.twoSideLighting
    }
    Rectangle {
        x: 17; y: 134; width: 266; height: 78; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 15; width: 238
            text: "If this option is set, lighting will be computed for the back faces of 3D objects as well, but at the expense of performance."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Compute Specular Color Separately + Card 3 (17, 244, 266x78)
    WinCheck {
        x: 17; y: 224; width: 248
        label: "Compute Specular Color Separately"
        checked: root.separateSpecular
        onToggled: root.separateSpecular = !root.separateSpecular
    }
    Rectangle {
        x: 17; y: 244; width: 266; height: 78; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 15; width: 238
            text: "If this option is set, the specular color will be summed after the texturing operation, instead of being applied before it."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Shadow Polygon Offset + field + Card 4 (17, 362, 266x88)
    Text {
        x: 17; y: 335
        text: "Shadow Polygon Offset"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 148; y: 332; width: 35; height: 21; radius: 5
        color: root.winFieldBg
        border.width: 1; border.color: root.winFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.shadowOffset
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: root.shadowOffset = text
        }
    }
    Rectangle {
        x: 17; y: 362; width: 266; height: 88; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 15; width: 238
            text: "Offsets the depth of the polygons being drawn in the shadow map. A high polygon offset reduces self shadowing artifacts but produces less accurate shadows"
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }
}
