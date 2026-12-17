import QtQuick
import Ambrosia

// Notes Archive preview browser pane, pixel-matched to macOS 26 Notes'
// ICArchiveNotesPreviewViewController.nib (512×420 pt).
Rectangle {
    id: root

    implicitWidth: 512
    implicitHeight: 420
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string headerTitle: "Do not localize"
    property string headerSubtitle: "Do not localize"
    property string statusTitle: "Do not localize"
    property string statusSubtitle: "Do not localize"
    property bool loading: true

    signal previousClicked()
    signal nextClicked()

    readonly property color primaryInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: Theme.dark ? "#d9d9d9" : "#4e4e4e"
    readonly property color arrowInk: Theme.dark ? "#636363" : "#c2c2c2"
    readonly property color spinnerInk: Theme.dark ? "#545454" : "#b8b8b8"

    // Previous arrow button (x=8, y=9, 21×21)
    Item {
        x: 8; y: 9; width: 21; height: 21
        Canvas {
            anchors.fill: parent
            property color ink: root.arrowInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(13.0, 10.5); ctx.lineTo(5.0, 10.5)
                ctx.moveTo(8.3, 7.2); ctx.lineTo(5.0, 10.5); ctx.lineTo(8.3, 13.8)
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
        x: 37; y: 4; width: root.width - 74; height: 16
        text: root.headerTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 37; y: 20; width: root.width - 74; height: 16
        text: root.headerSubtitle
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Next arrow button (x=width-29, y=9, 21×21)
    Item {
        x: root.width - 29; y: 9; width: 21; height: 21
        Canvas {
            anchors.fill: parent
            property color ink: root.arrowInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(8.0, 10.5); ctx.lineTo(16.0, 10.5)
                ctx.moveTo(12.7, 7.2); ctx.lineTo(16.0, 10.5); ctx.lineTo(12.7, 13.8)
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
            ctx.reset()
            ctx.translate(16, 16)
            ctx.lineCap = "round"
            ctx.lineWidth = 3.0
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                ctx.globalAlpha = 0.25 + 0.75 * (i / 7.0)
                ctx.strokeStyle = ink
                ctx.beginPath()
                ctx.moveTo(0, -7.0)
                ctx.lineTo(0, -13.5)
                ctx.stroke()
                ctx.restore()
            }
        }
    }

    // Centered status title + subtitle
    Text {
        x: 40; y: 208; width: root.width - 80; height: 22
        text: root.statusTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 17
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 40; y: 234; width: root.width - 80; height: 18
        text: root.statusSubtitle
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
