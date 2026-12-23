// macOS 27.3 Golden Gate CoreAudio Instrument Name selector bar — pixel-matched to AppleSynthAL-view-415x48
// (CoreAudioAUUI.bundle) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 415
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool selectorEnabled: false
    property int instrumentIndex: 0
    property var instruments: ["-"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color popupFill: selectorEnabled ? (dark ? "#353333" : "#ebebeb") : (dark ? "#2d2b2b" : "#f5f5f5")
    readonly property color popupText: selectorEnabled ? (dark ? "#e5e5e5" : "#303030") : (dark ? "#616060" : "#b6b6b6")

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 15
        width: 116
        height: 17
        text: "Instrument Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 137
        y: 13
        width: 261
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 12
            y: 0
            width: 224
            height: 24
            text: root.instruments[root.instrumentIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: instChevron
            x: 242
            y: 6
            width: 11
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupText
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.25, 1.25)
                ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 8.0)
                ctx.lineTo(5.25, 11.25)
                ctx.lineTo(8.5, 8.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { instChevron.requestPaint() }
                function onSelectorEnabledChanged() { instChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.selectorEnabled
            onClicked: root.instrumentIndex = (root.instrumentIndex + 1) % root.instruments.length
        }
    }
}
