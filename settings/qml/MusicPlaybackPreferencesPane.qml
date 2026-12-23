import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    property double crossfadeDuration: 2.0
    property bool soundEnhancerTop: false
    property double soundEnhancerLevel: 0.0
    property bool crossfadeSongs: true
    property bool soundEnhancer: true
    property bool soundCheck: false
    property bool enableLossless: true

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    implicitWidth: 640
    implicitHeight: 680
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e2e1e1" : "#212121"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color sliderTrack: root.dark ? "#393838" : "#e6e6e6"
    readonly property color sliderFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: root.dark ? "#6b6969" : "#a8a8a8"
    readonly property color knobBorder: root.dark ? "#393838" : "#d8d8d8"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component Label13: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component Label13Bold: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    component Label11: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
    }

    component CheckRow: Item {
        property bool checked: false
        property string label: ""
        property int boxOffsetY: 0
        height: boxOffsetY > 0 ? 24 : 16
        signal toggled()

        Rectangle {
            x: 0
            y: parent.boxOffsetY
            width: 16
            height: 16
            radius: 4.5
            color: parent.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.4, 8.4)
                    ctx.lineTo(6.9, 11.1)
                    ctx.lineTo(11.7, 5.1)
                    ctx.stroke()
                }
            }
        }

        Label13 {
            x: 22
            y: parent.boxOffsetY
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: parent.label
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    component PopupBtn: Rectangle {
        property string text: ""
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: parent.text
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.3)
                ctx.lineTo(5.0, 2.7)
                ctx.lineTo(7.6, 5.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.4, 8.7)
                ctx.lineTo(5.0, 11.3)
                ctx.lineTo(7.6, 8.7)
                ctx.stroke()
            }
        }
    }

    component PushBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    // Top row: Crossfade Duration (slider clipped at scroll viewport y=30 like macOS)
    Item {
        x: 0; y: 30; width: 640; height: 582
        clip: true

        // Slider 1 track & knob (shifted by -30 inside scroll clip)
        Rectangle {
            x: 286; y: 1; width: 242.5; height: 6; radius: 3
            color: root.sliderTrack
        }
        Rectangle {
            x: 286; y: 1; width: 21; height: 6; radius: 3
            color: root.sliderFill
        }
        Rectangle {
            x: 307; y: -3.5; width: 19; height: 15; radius: 7.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: root.knobBorder
        }
        // 12 tick dots below slider 1 (y=40.5 global -> y=10.5 local)
        Repeater {
            model: 12
            Rectangle {
                property real tx: 295.0 + index * (223.0 / 11.0)
                x: Math.round(tx * 2) / 2
                y: 10.5
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.tickColor
                visible: tx < 306 || tx > 327
            }
        }
    }

    Label13 {
        x: 145; y: 26; width: 123; height: 16
        text: "Crossfade Duration:"
        verticalAlignment: Text.AlignVCenter
    }
    Label11 { x: 284; y: 46; width: 14; horizontalAlignment: Text.AlignHCenter; text: "1" }
    Label11 { x: 385; y: 46; width: 53; horizontalAlignment: Text.AlignHCenter; text: "seconds" }
    Label11 { x: 511; y: 46; width: 20; horizontalAlignment: Text.AlignHCenter; text: "12" }

    // Rule 1
    Rectangle { x: 20; y: 69.5; width: 600; height: 1; color: root.ruleColor }

    // Sound Enhancer + slider 2
    CheckRow {
        x: 125; y: 79; width: 125
        boxOffsetY: 4
        checked: root.soundEnhancerTop
        label: "Sound Enhancer:"
        onToggled: root.soundEnhancerTop = !root.soundEnhancerTop
    }
    Rectangle {
        x: 258; y: 88; width: 242.5; height: 6; radius: 3
        color: root.sliderTrack
    }
    Rectangle {
        x: 258.5; y: 83.5; width: 19; height: 15; radius: 7.5
        color: "#ffffff"
        border.width: root.dark ? 0 : 0.5
        border.color: root.knobBorder
    }
    Repeater {
        model: 5
        Rectangle {
            property real tx: 267.5 + index * 55.625
            x: Math.round(tx * 2) / 2
            y: 97.5
            width: 1.5
            height: 1.5
            radius: 0.75
            color: root.tickColor
            visible: index > 0
        }
    }
    Label11 { x: 256; y: 105; width: 26; horizontalAlignment: Text.AlignHCenter; text: "low" }
    Label11 { x: 472; y: 105; width: 31; horizontalAlignment: Text.AlignHCenter; text: "high" }

    // Three checkboxes
    CheckRow {
        x: 125; y: 127; width: 140
        checked: root.crossfadeSongs
        label: "Crossfade Songs:"
        onToggled: root.crossfadeSongs = !root.crossfadeSongs
    }
    CheckRow {
        x: 125; y: 151; width: 140
        checked: root.soundEnhancer
        label: "Sound Enhancer:"
        onToggled: root.soundEnhancer = !root.soundEnhancer
    }
    CheckRow {
        x: 125; y: 175; width: 140
        checked: root.soundCheck
        label: "Sound Check"
        onToggled: root.soundCheck = !root.soundCheck
    }
    Label11 {
        x: 145; y: 199; width: 340
        text: "Automatically adjusts song playback volume to the same level."
    }

    // Streaming popup
    Label13 { x: 0; y: 225; width: 137; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Streaming:" }
    PopupBtn { x: 145; y: 221; width: 320; text: "High Quality (AAC 256 kbps)" }
    Label11 { x: 145; y: 253; width: 40; text: "TBD" }

    // Rule 2
    Rectangle { x: 20; y: 274.5; width: 600; height: 1; color: root.ruleColor }

    // Lossless Audio
    Label13Bold { x: 145; y: 284; height: 16; verticalAlignment: Text.AlignVCenter; text: "Lossless Audio" }
    CheckRow {
        x: 125; y: 308; width: 180
        checked: root.enableLossless
        label: "Enable Lossless Audio"
        onToggled: root.enableLossless = !root.enableLossless
    }
    Label13 { x: 0; y: 336; width: 137; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Streaming:" }
    PopupBtn { x: 145; y: 330; width: 320; text: "High Quality (AAC 256 kbps)" }

    Label13 { x: 71; y: 364; width: 66; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Download:" }
    PopupBtn { x: 145; y: 358; width: 320; text: "High Quality (AAC 256 kbps)" }

    Label11 {
        x: 145; y: 388; width: 455
        wrapMode: Text.WordWrap
        text: "Lossless files preserve every detail of the original audio. Turning this on will consume significantly more data."
    }

    // Rule 3
    Rectangle { x: 20; y: 423.5; width: 600; height: 1; color: root.ruleColor }

    // Spatial Audio
    Label13Bold { x: 145; y: 433; height: 16; verticalAlignment: Text.AlignVCenter; text: "Spatial Audio" }
    Label13 { x: 0; y: 461; width: 137; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Dolby Atmos:" }
    PopupBtn { x: 145; y: 455; width: 111; text: "Automatic" }

    Label13 { x: 18; y: 497; width: 119; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "HDMI Passthrough:" }
    PopupBtn { x: 145; y: 491; width: 201; text: "Off" }

    // Rule 4
    Rectangle { x: 20; y: 528.5; width: 600; height: 1; color: root.ruleColor }

    // Video Quality
    Label13Bold { x: 145; y: 538; height: 16; verticalAlignment: Text.AlignVCenter; text: "Video Quality" }
    Label13 { x: 0; y: 566; width: 137; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Streaming:" }
    PopupBtn { x: 145; y: 560; width: 173.5; text: "Good" }

    Label13 { x: 0; y: 594; width: 137; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Download:" }
    Item {
        x: 145; y: 589; width: 197.5; height: 23
        clip: true
        PopupBtn { x: 0; y: 0; width: 197.5; height: 24; text: "Up to HD" }
    }

    // Footer rule & buttons
    Rectangle { x: 0; y: 619.5; width: 640; height: 1; color: root.ruleColor }

    Rectangle {
        x: 20; y: 633; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    PushBtn { x: 476; y: 633; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    PushBtn { x: 554; y: 633; width: 66; label: "OK"; onClicked: root.okClicked() }
}
