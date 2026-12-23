// QuartzRenderInImagePane.qml — Quartz Composer Render In Image inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCRenderInImageUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int formatIndex: 0
    property bool disableDepthBuffer: false
    property bool enableFeedback: false
    property bool disableColorCorrection: false

    readonly property var formatItems: [
        "Default", "8 Bits Per Pixel", "16 Bits Per Pixel", "32 Bits Per Pixel"
    ]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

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

    // Top row: Format
    Text {
        x: 19; y: 12
        text: "Format:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 73; y: 10; width: 180; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.winPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.formatItems[root.formatIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: fmtChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { fmtChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.formatIndex = (root.formatIndex + 1) % root.formatItems.length
        }
    }

    // Disable Depth Buffer + Card 1 (17, 68, 266x105)
    WinCheck {
        x: 17; y: 48; width: 265
        label: "Disable Depth Buffer"
        checked: root.disableDepthBuffer
        onToggled: root.disableDepthBuffer = !root.disableDepthBuffer
    }
    Rectangle {
        x: 17; y: 68; width: 266; height: 105; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 238
            text: "If this option is checked, then Render in Image won't have a depth buffer. This will reduce the amount of VRAM used, but rendering won't be correct if any of the subpatches requires a depth buffer."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Enable Feedback Rendering + Card 2 (17, 204, 266x105)
    WinCheck {
        x: 17; y: 184; width: 265
        label: "Enable Feedback Rendering"
        checked: root.enableFeedback
        onToggled: root.enableFeedback = !root.enableFeedback
    }
    Rectangle {
        x: 17; y: 204; width: 266; height: 105; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 17; width: 238
            text: "If this option is checked, then the Render in Image color buffer will contain the previously rendered image, allowing feedback based rendering. This will increase the amount of VRAM used."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Disable Color Correction (17, 321)
    WinCheck {
        x: 17; y: 321; width: 198
        label: "Disable Color Correction"
        checked: root.disableColorCorrection
        onToggled: root.disableColorCorrection = !root.disableColorCorrection
    }
}
