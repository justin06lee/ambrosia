// SafariClearHistorySheet.qml — macOS 27.3 Safari Clear Browsing Data & Cloud History sheet
// Nib: Safari.framework/ClearBrowsingDataAndCloudHistoryPanel.nib (421x149)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 421
    implicitHeight: 149
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string heading: "Clearing history will remove related cookies and other website data."
    property string detail: "History will be cleared from devices signed into your account."
    property string rangeLabel: "all history"
    property bool showSpinner: true

    signal helpClicked()
    signal rangeClicked()
    signal cancelClicked()
    signal clearHistoryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color helpGlyph: dark ? "#e0e0e0" : "#242424"

    color: bgColor

    // Original Ambrosia 64x64 blue folder + shortcut emblem
    Canvas {
        id: folderIcon
        x: 20; y: 22; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            ctx.fillStyle = "#48b6f2"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 4, 4)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 6, 6)
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd0ff")
            fg.addColorStop(1.0, "#43b4f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 39, 6, 6)
            ctx.fill()

            ctx.fillStyle = "#ececec"
            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.stroke()

            ctx.fillStyle = "#1c1c1c"
            ctx.beginPath()
            ctx.moveTo(7.8, 57.5)
            ctx.quadraticCurveTo(7.4, 52.0, 11.4, 51.6)
            ctx.lineTo(11.4, 49.4)
            ctx.lineTo(15.2, 52.4)
            ctx.lineTo(11.4, 55.4)
            ctx.lineTo(11.4, 53.4)
            ctx.quadraticCurveTo(9.4, 53.7, 9.2, 57.5)
            ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { folderIcon.requestPaint() }
        }
    }

    Text {
        x: 92; y: 22; width: 311
        text: root.matchNib ? "Message text (do not localize)" : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
        elide: Text.ElideRight
    }

    Text {
        x: 92; y: 45; width: 311
        text: root.matchNib ? "Informative text (do not localize)" : root.detail
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        elide: Text.ElideRight
    }

    Text {
        x: 92; y: 73; width: 36
        text: "Clear"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // PopUp button
    Rectangle {
        x: 133; y: 69; width: 57.5; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill
        Text {
            visible: !root.matchNib
            anchors.verticalCenter: parent.verticalCenter
            x: 8; width: parent.width - 26
            text: root.rangeLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
            elide: Text.ElideRight
        }
        Canvas {
            id: popChev
            x: parent.width - 17; y: 5; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2)
                ctx.lineTo(6.0, 2.2)
                ctx.lineTo(9.0, 5.2)
                ctx.moveTo(3.0, 8.8)
                ctx.lineTo(6.0, 11.8)
                ctx.lineTo(9.0, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popChev.requestPaint() }
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.rangeClicked()
        }
    }

    // 8-spoke macOS 27.3 32x32 progress spinner
    Canvas {
        id: spinner
        x: 194.5; y: 58.5; width: 32; height: 32
        visible: root.showSpinner
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 16.0
            var cy = 16.0
            var darkColors = [
                "#605f5f", "#585757", "#525050", "#4a4848",
                "#424040", "#3a3939", "#333131", "#2b2929"
            ]
            var lightColors = [
                "#b9b9b9", "#c2c2c2", "#cacaca", "#d3d3d3",
                "#dcdcdc", "#e5e5e5", "#eeeeee", "#f7f7f7"
            ]
            var colors = root.dark ? darkColors : lightColors
            ctx.lineWidth = 3.2
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                // Counter-clockwise from 12 o'clock (-pi/2)
                var angle = -Math.PI / 2 - i * (Math.PI / 4)
                var r1 = 7.6
                var r2 = 14.2
                ctx.strokeStyle = colors[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(angle) * r1, cy + Math.sin(angle) * r1)
                ctx.lineTo(cx + Math.cos(angle) * r2, cy + Math.sin(angle) * r2)
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinner.requestPaint() }
        }
    }

    // Circular ? help button
    Rectangle {
        x: 21; y: 104; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.helpGlyph
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    Rectangle {
        x: 211; y: 105; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 297; y: 105; width: 103; height: 24; radius: 6
        color: clearMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Clear History"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: clearMa
            anchors.fill: parent
            onClicked: root.clearHistoryClicked()
        }
    }
}
