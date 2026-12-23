// QuartzImageLoaderPane.qml — Quartz Composer Image Importer inspector pane
// Nib: QuartzComposer.framework/QCImageLoaderUI-view-300x376 (300x376)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 376
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool disableColorCorrection: false
    property bool fillBackground: false
    property bool extractAllImages: false
    signal importRequested()
    signal reloadRequested()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color recessedBg: dark ? "#363434" : "#eaeaea"
    readonly property color recessedText: dark ? "#e0e0e0" : "#242424"
    readonly property color accentBlue: dark ? "#1884ff" : "#0572f4"
    readonly property color wellBorder: dark ? "#181717" : "#8f8f8f"
    readonly property color cardCbOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardCbOnBg: dark ? "#4a4848" : "#d3d3d3"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

    component CardCheck: Item {
        id: chk
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: chk.checked ? root.cardCbOnBg : root.cardCbOffBg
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

    // Card 1: Image Data (17, 18, 266x233)
    Text {
        x: 28; y: 6
        text: "Image Data"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 233; radius: 10
        color: root.cardBg

        // Import From File... recessed button
        Rectangle {
            x: 22
            y: 16
            width: 190
            height: 14
            radius: 4
            color: root.recessedBg
            Text {
                anchors.centerIn: parent
                text: "Import From File..."
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.recessedText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.importRequested()
            }
        }

        // Reload recessed icon button
        Rectangle {
            x: 224
            y: 15
            width: 16
            height: 14
            radius: 4
            color: root.recessedBg
            Canvas {
                id: reloadCanvas
                anchors.fill: parent
                Connections {
                    target: root
                    function onDarkChanged() { reloadCanvas.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    const cx = width / 2, cy = height / 2 + 0.5
                    ctx.strokeStyle = root.accentBlue
                    ctx.lineWidth = 1.25
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(cx, cy, 4.2, -0.35, Math.PI * 1.45, false)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(cx + 0.6, cy - 6.0)
                    ctx.lineTo(cx + 3.2, cy - 3.9)
                    ctx.lineTo(cx + 0.6, cy - 1.8)
                    ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.reloadRequested()
            }
        }

        // Image well (abs 37, 60, 222x168 -> rel 20, 42)
        Rectangle {
            x: 20; y: 42; width: 222; height: 168
            color: root.cardBg
            border.width: 1
            border.color: root.wellBorder
        }
    }

    // Card 2: Image Options (17, 277, 266x83)
    Text {
        x: 28; y: 265
        text: "Image Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 277; width: 266; height: 83; radius: 10
        color: root.cardBg

        CardCheck {
            x: 13; y: 10; width: 215
            label: "Disable Color Correction"
            checked: root.disableColorCorrection
            onToggled: root.disableColorCorrection = !root.disableColorCorrection
        }
        CardCheck {
            x: 13; y: 30; width: 215
            label: "Fill Background"
            checked: root.fillBackground
            onToggled: root.fillBackground = !root.fillBackground
        }
        CardCheck {
            x: 13; y: 50; width: 215
            label: "Extract All Images"
            checked: root.extractAllImages
            onToggled: root.extractAllImages = !root.extractAllImages
        }
    }
}
