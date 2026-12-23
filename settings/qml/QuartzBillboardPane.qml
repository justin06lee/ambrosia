// QuartzBillboardPane.qml — Quartz Composer Billboard inspector pane
// Nib: QuartzComposer.framework/QCBillboardUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int dimensionsMode: 0
    property bool cropToVisible: true
    property bool nativeCoreImage: true

    readonly property var modeItems: ["Real Size", "Custom Size", "Auto Width", "Auto Height"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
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

    // Top row: Dimensions Mode
    Text {
        x: 17; y: 22
        text: "Dimensions Mode:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 127; y: 20; width: 156; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.winPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.modeItems[root.dimensionsMode]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: modeChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { modeChev.requestPaint() }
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
            onClicked: root.dimensionsMode = (root.dimensionsMode + 1) % root.modeItems.length
        }
    }

    // Crop checkbox + card
    WinCheck {
        x: 17; y: 54; width: 231
        label: "Crop Images to Visible Area"
        checked: root.cropToVisible
        onToggled: root.cropToVisible = !root.cropToVisible
    }
    Rectangle {
        x: 17; y: 75; width: 266; height: 74; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 12; width: 238
            text: "If enabled, images will be implicitely cropped to their actual visible area in the destination context before being rendered."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Native Core Image checkbox + card
    WinCheck {
        x: 17; y: 162; width: 231
        label: "Native Core Image Rendering"
        checked: root.nativeCoreImage
        onToggled: root.nativeCoreImage = !root.nativeCoreImage
    }
    Rectangle {
        x: 17; y: 183; width: 266; height: 101; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 12; width: 238
            text: "If enabled, images resulting from Core Image filters render directly to the destination context to ensure maximum quality, but possibly at the expense of performance."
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
