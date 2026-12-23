// SafariWhatsNewCard.qml — macOS 27.3 Safari Start Page "What's New in Safari" feature card
// Nib: Safari.framework/StartPageFeatureAvailabilityCollectionViewItem.nib (760x262)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 760
    implicitHeight: 262
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string heading: "What\u2019s New in Safari"
    property string item1Title: "Profiles"
    property string item1Detail: "Keep browsing separate"
    property string item2Title: "Highlights"
    property string item2Detail: "Helpful page info"
    property string item3Title: "Reader"
    property string item3Detail: "Distraction-free view"
    property string item4Title: "Extensions"
    property string item4Detail: "Customize your web"

    readonly property color bgColor: dark ? "#282828" : "#f0f0f0"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subLabelColor: dark ? "#a4a4a4" : "#717171"
    readonly property color accentBlue: dark ? "#0a84ff" : "#007aff"

    color: bgColor

    Text {
        x: 20; y: 30; width: 720
        horizontalAlignment: Text.AlignHCenter
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Bold
        color: root.labelColor
    }

    // Feature 1: Stacked windows + profile badge (original Ambrosia vector)
    Canvas {
        id: ico1
        x: 228.5; y: 92.5; width: 33; height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.fillStyle = root.accentBlue
            ctx.lineWidth = 1.6
            ctx.beginPath()
            ctx.roundedRect(3, 4, 17, 17, 3.5, 3.5)
            ctx.stroke()
            ctx.fillStyle = root.bgColor
            ctx.beginPath()
            ctx.roundedRect(8, 9, 17, 17, 3.5, 3.5)
            ctx.fill()
            ctx.stroke()
            ctx.fillStyle = root.accentBlue
            ctx.beginPath()
            ctx.arc(24.5, 24.5, 5.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = root.bgColor
            ctx.beginPath()
            ctx.arc(24.5, 23.0, 1.8, 0, Math.PI * 2)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(24.5, 28.2, 3.2, Math.PI * 1.15, Math.PI * 1.85)
            ctx.fill()
        }
        Connections { target: root; function onDarkChanged() { ico1.requestPaint() } }
    }
    Text {
        x: 276; y: 96; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item1Title
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor
    }
    Text {
        x: 276; y: 110; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item1Detail
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.subLabelColor
    }

    // Feature 2: Sparkle highlights tile (original Ambrosia vector)
    Canvas {
        id: ico2
        x: 397; y: 92; width: 31; height: 30.5
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.fillStyle = root.accentBlue
            ctx.lineWidth = 1.6
            ctx.beginPath()
            ctx.roundedRect(3, 4, 17, 17, 3.5, 3.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.roundedRect(9, 10, 17, 17, 3.5, 3.5)
            ctx.fill()
            // Four-point star cutout
            ctx.fillStyle = root.bgColor
            ctx.beginPath()
            ctx.moveTo(19, 13)
            ctx.quadraticCurveTo(19, 17.5, 23.5, 17.5)
            ctx.quadraticCurveTo(19, 17.5, 19, 22)
            ctx.quadraticCurveTo(19, 17.5, 14.5, 17.5)
            ctx.quadraticCurveTo(19, 17.5, 19, 13)
            ctx.closePath()
            ctx.fill()
        }
        Connections { target: root; function onDarkChanged() { ico2.requestPaint() } }
    }
    Text {
        x: 444; y: 96; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item2Title
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor
    }
    Text {
        x: 444; y: 110; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item2Detail
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.subLabelColor
    }

    // Feature 3: Sidebar window icon (original Ambrosia vector)
    Canvas {
        id: ico3
        x: 229; y: 183.5; width: 30; height: 33
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.roundedRect(3, 6, 24, 19, 4, 4)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(10.5, 6)
            ctx.lineTo(10.5, 25)
            ctx.moveTo(5.8, 11)
            ctx.lineTo(7.8, 11)
            ctx.moveTo(5.8, 14.5)
            ctx.lineTo(7.8, 14.5)
            ctx.moveTo(5.8, 18)
            ctx.lineTo(7.8, 18)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { ico3.requestPaint() } }
    }
    Text {
        x: 276; y: 186; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item3Title
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor
    }
    Text {
        x: 276; y: 200; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item3Detail
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.subLabelColor
    }

    // Feature 4: Puzzle extension icon (original Ambrosia vector)
    Canvas {
        id: ico4
        x: 397.5; y: 182.5; width: 30; height: 33.5
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(5, 7)
            ctx.lineTo(20, 7)
            ctx.lineTo(20, 12)
            ctx.arc(22.6, 15.5, 3.2, -Math.PI * 0.65, Math.PI * 0.65, false)
            ctx.lineTo(20, 24)
            ctx.lineTo(5, 24)
            ctx.lineTo(5, 19)
            ctx.arc(7.6, 15.5, 3.0, Math.PI * 0.65, -Math.PI * 0.65, true)
            ctx.closePath()
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { ico4.requestPaint() } }
    }
    Text {
        x: 444; y: 186; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item4Title
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor
    }
    Text {
        x: 444; y: 200; width: 112
        text: root.matchNib ? "<Do not localize>" : root.item4Detail
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.subLabelColor
    }
}
