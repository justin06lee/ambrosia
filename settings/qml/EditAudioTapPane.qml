// macOS 27.3 Audio MIDI Setup Edit Audio Tap pane — pixel-matched to
// Audio MIDI Setup_EditAudioTapStoryboard_EditTapID-view-389x408 in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 389
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string tapName: "Tap Name"
    property bool muted: false
    property var includeModes: ["only these processes:", "all processes except:"]
    property int includeModeIndex: 0
    property int selectedProcess: -1
    property bool deviceEnabled: false

    signal helpRequested()
    signal addProcessRequested()
    signal removeProcessRequested(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color labelColor: dark ? "#e0e0e0" : "#242424"
    readonly property color waveColor: dark ? "#8e8e8e" : "#707070"
    readonly property color boxOff: dark ? "#393838" : "#e6e6e6"
    readonly property color boxOn: dark ? "#434141" : "#dbdbdb"
    readonly property color checkColor: dark ? "#e3e2e2" : "#212121"
    readonly property color popupEnFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color popupEnText: dark ? "#e0e0e0" : "#242424"
    readonly property color popupDisText: dark ? "#616060" : "#b6b6b6"
    readonly property color chevEnColor: dark ? "#e0e0e0" : "#242424"
    readonly property color chevDisColor: dark ? "#5a5959" : "#b6b6b6"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#404040" : "#e8e8e8"
    readonly property color plusColor: dark ? "#e0e0e0" : "#242424"
    readonly property color minusDisColor: dark ? "#5b5b5b" : "#b2b2b2"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header row: Tap Name + broadcast icon + Mute checkbox + ? button
    Text {
        x: 20
        y: 20
        width: 72
        height: 17
        text: root.tapName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Broadcast wave glyph ((•))
    Canvas {
        id: waveIcon
        x: 92
        y: 20
        width: 19
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = root.waveColor
            ctx.strokeStyle = root.waveColor
            ctx.lineWidth = 1.2
            ctx.lineCap = "round"
            var cx = 9.5, cy = 8.0
            ctx.beginPath(); ctx.arc(cx, cy, 1.3, 0, Math.PI * 2); ctx.fill()
            // Inner arcs
            ctx.beginPath(); ctx.arc(cx, cy, 3.8, -0.75, 0.75); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 3.8, Math.PI - 0.75, Math.PI + 0.75); ctx.stroke()
            // Outer arcs
            ctx.beginPath(); ctx.arc(cx, cy, 6.8, -0.85, 0.85); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 6.8, Math.PI - 0.85, Math.PI + 0.85); ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { waveIcon.requestPaint() } }
    }

    // Mute checkbox (131,20)
    Item {
        x: 131
        y: 20
        width: 70
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.muted ? root.boxOn : root.boxOff
            Canvas {
                id: muteChk
                anchors.fill: parent
                visible: root.muted
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkColor
                    ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { muteChk.requestPaint() }
                    function onMutedChanged() { muteChk.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0; width: 48; height: 16
            text: "Mute"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.muted = !root.muted }
    }

    // Circular ? help button (345,20 24x24)
    Rectangle {
        x: 345
        y: 20
        width: 24
        height: 24
        radius: 12
        color: root.popupEnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont; font.pixelSize: 14; color: root.popupEnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpRequested() }
    }

    // Includes audio from row (y=40..64)
    Text {
        x: 28
        y: 44
        width: 124
        height: 16
        text: "Includes audio from"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 151.5
        y: 40
        width: 180
        height: 24
        radius: 6
        color: root.popupEnFill

        Text {
            x: 12; y: 4; width: parent.width - 28; height: 16
            text: root.includeModes[root.includeModeIndex] || "only these processes:"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.popupEnText
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }
        Canvas {
            id: p1Chev
            x: parent.width - 17; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevEnColor
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8); ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { p1Chev.requestPaint() } }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.includeModeIndex = (root.includeModeIndex + 1) % root.includeModes.length
        }
    }

    // Processes list box (28,68 333x75)
    Rectangle {
        x: 28
        y: 68
        width: 333
        height: 75
        color: root.listBg
        border.width: 1
        border.color: root.listBorder
    }

    // + / - buttons (28,146)
    Item {
        x: 28; y: 146; width: 16; height: 16
        Rectangle { x: 0; y: 7.5; width: 11; height: 1; color: root.plusColor }
        Rectangle { x: 5; y: 2.5; width: 1; height: 11; color: root.plusColor }
        MouseArea { anchors.fill: parent; onClicked: root.addProcessRequested() }
    }
    Item {
        x: 49; y: 146; width: 16; height: 16
        Rectangle { x: 0; y: 7.5; width: 10.5; height: 1; color: root.selectedProcess >= 0 ? root.plusColor : root.minusDisColor }
        MouseArea {
            anchors.fill: parent
            enabled: root.selectedProcess >= 0
            onClicked: root.removeProcessRequested(root.selectedProcess)
        }
    }

    // Audio Device row
    Text {
        x: 28; y: 181; width: 83.5; height: 16
        text: "Audio Device:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 117.5; y: 176; width: 243.5; height: 24; radius: 6
        color: root.deviceEnabled ? root.popupEnFill : root.popupDisFill
        Text {
            x: 12; y: 4; width: parent.width - 28; height: 16
            text: "Any"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.deviceEnabled ? root.popupEnText : root.popupDisText
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: d1Chev
            x: parent.width - 17; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.deviceEnabled ? root.chevEnColor : root.chevDisColor
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8); ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { d1Chev.requestPaint() } }
        }
    }

    // Stream row
    Text {
        x: 28; y: 207; width: 83.5; height: 16
        text: "Stream:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 119.5; y: 207; width: 241.5; height: 24; radius: 6
        color: root.deviceEnabled ? root.popupEnFill : root.popupDisFill
        Text {
            x: 12; y: 4; width: parent.width - 28; height: 16
            text: "All"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.deviceEnabled ? root.popupEnText : root.popupDisText
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            id: d2Chev
            x: parent.width - 17; y: 4; width: 12; height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.deviceEnabled ? root.chevEnColor : root.chevDisColor
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8); ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { d2Chev.requestPaint() } }
        }
    }

    // Aggregate devices section
    Text {
        x: 28; y: 246; width: 350; height: 16
        text: "This audio tap is being used in these aggregate devices:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 28
        y: 269
        width: 333
        height: 73.5
        color: root.listBg
        border.width: 1
        border.color: root.listBorder
    }
}
