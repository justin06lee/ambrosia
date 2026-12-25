import QtQuick
import Ambrosia

// Notes Archive preview browser pane, pixel-matched to macOS 27.3 Notes'
// ICArchiveNotesPreviewViewController.nib (512×420 pt).
Rectangle {
    id: root

    implicitWidth: 512
    implicitHeight: 420
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string headerTitle: "Do not localize"
    property string headerSubtitle: "Do not localize"
    property string statusTitle: "Do not localize"
    property string statusSubtitle: "Do not localize"
    property bool loading: true

    signal previousClicked()
    signal nextClicked()

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: dark ? "#b5b4b4" : "#4e4e4e"
    readonly property color btnPillFill: dark ? "#323131" : "#f5f5f5"
    readonly property color arrowInk: dark ? "#8e8d8d" : "#8d8d8d"
    readonly property color spinnerInk: dark ? "#767575" : "#a7a7a7"

    // Previous arrow pill button (x=8, y=10.5, 18.5×18.5)
    Rectangle {
        x: 8; y: 10.5; width: 18.5; height: 18.5; radius: 9.25
        color: root.btnPillFill
        Canvas {
            anchors.fill: parent
            property color ink: root.arrowInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(12.5, 9.25); ctx.lineTo(5.8, 9.25)
                ctx.moveTo(8.8, 6.25); ctx.lineTo(5.8, 9.25); ctx.lineTo(8.8, 12.25)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previousClicked()
        }
    }

    // Header title + subtitle
    Text {
        x: 37; y: 4.5; width: root.width - 74; height: 16
        text: root.headerTitle
        color: root.primaryInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 37; y: 20.5; width: root.width - 74; height: 16
        text: root.headerSubtitle
        color: root.secondaryInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Next arrow pill button (x=width-26.5, y=10.5, 18.5×18.5)
    Rectangle {
        x: root.width - 26.5; y: 10.5; width: 18.5; height: 18.5; radius: 9.25
        color: root.btnPillFill
        Canvas {
            anchors.fill: parent
            property color ink: root.arrowInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.0, 9.25); ctx.lineTo(12.7, 9.25)
                ctx.moveTo(9.7, 6.25); ctx.lineTo(12.7, 9.25); ctx.lineTo(9.7, 12.25)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextClicked()
        }
    }

    // Centered 8-spoke progress spinner (240, 214, 32×32)
    Canvas {
        visible: root.loading
        x: Math.round((root.width - 32) / 2)
        y: 214
        width: 32; height: 32
        property color ink: root.spinnerInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.translate(16, 16)
            ctx.lineCap = "round"
            ctx.lineWidth = 3.0
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                var t = ((8 - i) % 8 === 0 ? 7 : (i - 1)) / 7.0
                ctx.globalAlpha = 0.08 + 0.85 * t
                ctx.strokeStyle = ink
                ctx.beginPath()
                ctx.moveTo(0, -7.0)
                ctx.lineTo(0, -13.5)
                ctx.stroke()
                ctx.restore()
            }
        }
    }

    // Centered status title + flush-left subtitle
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 207.5
        spacing: 9.5
        Text {
            text: root.statusTitle
            color: root.primaryInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 17 })
        }
        Text {
            text: root.statusSubtitle
            color: root.secondaryInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
        }
    }
}
