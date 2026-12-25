import QtQuick
import Ambrosia

// Music Settings Playback preference pane, pixel-matched to macOS 27.3 Music's
// MAPreferences.storyboardc Playback tab (640×1000 pt).
Rectangle {
    id: root

    implicitWidth: 640
    implicitHeight: 1000
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property real crossfadeSeconds: 2
    property bool soundEnhancerTop: false
    property real soundEnhancerValue: 0
    property bool crossfadeSongs: true
    property bool soundEnhancer: true
    property bool soundCheck: false
    property string streamingQuality: "High Quality (AAC 256 kbps)"
    property bool losslessEnabled: true
    property string losslessStreaming: "High Quality (AAC 256 kbps)"
    property string losslessDownload: "High Quality (AAC 256 kbps)"
    property string dolbyAtmos: "Automatic"
    property string hdmiPassthrough: "Off"
    property string videoStreaming: "Good"
    property string videoDownload: "Up to HD"

    signal helpClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: root.dark ? "#e3e3e3" : "#343434"
    readonly property color divCol: root.dark ? "#474646" : "#eaeaea"
    readonly property color ctrlFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: root.dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: root.dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkOnTick: root.dark ? "#e5e5e5" : "#262626"
    readonly property color trackCol: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color activeTrackCol: root.dark ? "#565454" : "#c5c5c5"
    readonly property color tickCol: root.dark ? "#5a5959" : "#bdbdbd"

    component PlayCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 125; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.cbInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component PlayPopup: Rectangle {
        property string label: ""
        signal clicked()
        x: 145; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Crossfade Duration slider (track x=286, y=351, w=243, h=6; thumb x=306.5, y=346, w=20, h=16)
    Text { x: 135; y: 346.5; width: 130.5; height: 16; text: "Crossfade Duration:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 286; y: 351; width: 243; height: 6; radius: 3; color: root.trackCol }
    Rectangle { x: 286; y: 351; width: 30; height: 6; radius: 3; color: root.activeTrackCol }
    Rectangle { x: 306.5; y: 346; width: 20; height: 16; radius: 8; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
    Repeater {
        model: 12
        Rectangle {
            x: 294 + index * 20.4; y: 361; width: 1.5; height: 1.5; radius: 0.75
            color: root.tickCol
        }
    }
    Text { x: 287; y: 366.5; text: "1"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Text { x: 388.5; y: 366.5; text: "seconds"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Text { x: 515; y: 366.5; text: "12"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Rectangle { x: 20; y: 389.5; width: 600; height: 1; color: root.divCol }

    // Sound Enhancer top slider (track x=256.5, y=408, w=244, h=6; thumb x=258, y=403, w=20, h=16)
    PlayCheck { y: 403; width: 128; checked: root.soundEnhancerTop; label: "Sound Enhancer:"; onToggled: root.soundEnhancerTop = !root.soundEnhancerTop }
    Rectangle { x: 256.5; y: 408; width: 244; height: 6; radius: 3; color: root.trackCol }
    Rectangle { x: 258; y: 403; width: 20; height: 16; radius: 8; color: "#ffffff"; border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4" }
    Repeater {
        model: 5
        Rectangle {
            x: 266 + index * 56.5; y: 418; width: 1.5; height: 1.5; radius: 0.75
            color: root.tickCol
        }
    }
    Text { x: 260; y: 425.5; text: "low"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Text { x: 475.5; y: 425.5; text: "high"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    PlayCheck { y: 447; width: 160; checked: root.crossfadeSongs; label: "Crossfade Songs:"; onToggled: root.crossfadeSongs = !root.crossfadeSongs }
    PlayCheck { y: 471; width: 160; checked: root.soundEnhancer; label: "Sound Enhancer:"; onToggled: root.soundEnhancer = !root.soundEnhancer }
    PlayCheck { y: 495; width: 140; checked: root.soundCheck; label: "Sound Check"; onToggled: root.soundCheck = !root.soundCheck }
    Text { x: 145; y: 519.5; text: "Automatically adjusts song playback volume to the same level."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Text { x: 50; y: 545.5; width: 86.5; height: 16; text: "Streaming:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 541; width: 320; label: root.streamingQuality }
    Text { x: 145; y: 573.5; text: "TBD"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Rectangle { x: 20; y: 594.5; width: 600; height: 1; color: root.divCol }

    // Lossless Audio
    Text { x: 145; y: 604.5; text: "Lossless Audio"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    PlayCheck { y: 628; width: 180; checked: root.losslessEnabled; label: "Enable Lossless Audio"; onToggled: root.losslessEnabled = !root.losslessEnabled }

    Text { x: 50; y: 656.5; width: 86.5; height: 16; text: "Streaming:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 650; width: 320; label: root.losslessStreaming }

    Text { x: 50; y: 684.5; width: 86.5; height: 16; text: "Download:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 678; width: 320; label: root.losslessDownload }

    Text {
        x: 145; y: 708.5; width: 455
        text: "Lossless files preserve every detail of the original audio. Turning this on will consume\nsignificantly more data."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    Rectangle { x: 20; y: 743.5; width: 600; height: 1; color: root.divCol }

    // Spatial Audio
    Text { x: 145; y: 753.5; text: "Spatial Audio"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    Text { x: 35; y: 781.5; width: 101.5; height: 16; text: "Dolby Atmos:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 775; width: 111; label: root.dolbyAtmos }

    Text { x: 15; y: 817.5; width: 121.5; height: 16; text: "HDMI Passthrough:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 811; width: 201; label: root.hdmiPassthrough }

    Rectangle { x: 20; y: 848.5; width: 600; height: 1; color: root.divCol }

    // Video Quality
    Text { x: 145; y: 858.5; text: "Video Quality"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    Text { x: 50; y: 886.5; width: 86.5; height: 16; text: "Streaming:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 880; width: 173.5; label: root.videoStreaming }

    Text { x: 50; y: 915.5; width: 86.5; height: 16; text: "Download:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PlayPopup { y: 909; width: 197.5; height: 23; label: root.videoDownload }

    // Bottom full-width divider (y=939.5)
    Rectangle { x: 0; y: 939.5; width: root.width; height: 1; color: root.divCol }

    // Help button (x=20, y=953, 24×24, r=12)
    Rectangle {
        x: 20; y: 953; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    // Cancel button (x=476, y=953, 66×24, r=7)
    Rectangle {
        x: 476; y: 953; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    // OK button (x=554, y=953, 66×24, r=7)
    Rectangle {
        x: 554; y: 953; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
