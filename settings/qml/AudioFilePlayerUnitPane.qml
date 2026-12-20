// macOS 27.3 Golden Gate CoreAudio Audio File Player Unit pane — pixel-matched to AFPUI-view-340x333
// (CoreAudioAUUI.bundle) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 340
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string selectedFile: "no file selected"
    property string sampleRateText: "192000 Hz"
    property string lengthText: ""
    property string timecodeText: "00:00:00"
    property bool autoplay: true
    property bool playing: false

    signal previousClicked()
    signal playPauseClicked()
    signal nextClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowAlt: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color tableBorderInner: dark ? "#3a3a3a" : "#ededed"
    readonly property color hdrLine: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrLineSub: dark ? "#343434" : "#eaeaea"
    readonly property color hdrDiv: dark ? "#414141" : "#e5e5e5"
    readonly property color gridEven: dark ? "#424242" : "#eaeaea"
    readonly property color gridOdd: dark ? "#4e4e4e" : "#dfe0e0"
    readonly property color pillFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color labelColor: dark ? "#e5e5e5" : "#262626"
    readonly property color cbLabelColor: dark ? "#e5e5e5" : "#262626"
    readonly property color cbFillChecked: dark ? "#0d7eff" : "#0078fb"
    readonly property color cbFillUnchecked: dark ? "#403f3f" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top Audio Files table (10,10 320x107)
    Item {
        x: 10
        y: 10
        width: 320
        height: 107

        Rectangle {
            anchors.fill: parent
            color: root.tableBg
            border.width: 0.5
            border.color: root.tableBorder
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                color: "transparent"
                border.width: 0.5
                border.color: root.tableBorderInner
            }
        }

        // Header label & right divider
        Text {
            x: 11
            y: 1
            width: 300
            height: 27
            text: "Audio Files +..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 316
            y: 7
            width: 1
            height: 16
            color: root.hdrDiv
        }

        // Header bottom hairline
        Rectangle { x: 1; y: 28; width: 318; height: 1; color: root.hdrLine }
        Rectangle { x: 1; y: 29; width: 318; height: 0.5; color: root.hdrLineSub }

        // Alternating 15pt rows (clipped inside 1..106)
        Item {
            x: 1; y: 29; width: 318; height: 77; clip: true
            Rectangle { x: 0; y: 15; width: 318; height: 15; color: root.rowAlt }
            Rectangle { x: 0; y: 45; width: 318; height: 15; color: root.rowAlt }
            Rectangle { x: 0; y: 75; width: 318; height: 2; color: root.rowAlt }
        }
    }

    // Selected file title
    Text {
        x: 11
        y: 125
        width: 240
        height: 14
        text: root.selectedFile
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Sample Rate & Length capsule (10,141 320x19)
    Rectangle {
        x: 10
        y: 141
        width: 320
        height: 19
        radius: 9.5
        color: root.pillFill

        Text {
            x: 145
            y: 4
            width: 64
            height: 11
            text: "Sample Rate:"
            font.family: Theme.uiFont
            font.pixelSize: 9
            font.weight: Font.Bold
            color: root.labelColor
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 215
            y: 4
            width: 55
            height: 11
            text: root.sampleRateText
            font.family: Theme.uiFont
            font.pixelSize: 9
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 268
            y: 4
            width: 38
            height: 11
            text: "Length:"
            font.family: Theme.uiFont
            font.pixelSize: 9
            font.weight: Font.Bold
            color: root.labelColor
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 309
            y: 4
            width: 64
            height: 11
            visible: root.lengthText.length > 0
            text: root.lengthText
            font.family: Theme.uiFont
            font.pixelSize: 9
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Transport buttons (Prev, Play/Pause, Next)
    Rectangle {
        x: 12.5
        y: 170
        width: 18
        height: 18
        radius: 9
        color: root.btnFill
        MouseArea { anchors.fill: parent; onClicked: root.previousClicked() }
    }

    Rectangle {
        x: 37
        y: 166
        width: 26
        height: 26
        radius: 13
        color: root.btnFill

        Rectangle {
            anchors.centerIn: parent
            width: 1.5
            height: 1.5
            radius: 0.75
            color: "#ebeef2"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: { root.playing = !root.playing; root.playPauseClicked() }
        }
    }

    Rectangle {
        x: 68.5
        y: 170
        width: 18
        height: 18
        radius: 9
        color: root.btnFill
        MouseArea { anchors.fill: parent; onClicked: root.nextClicked() }
    }

    // Timecode box (outer 1pt border)
    Rectangle {
        x: 135
        y: 166
        width: 70.5
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            anchors.centerIn: parent
            text: root.timecodeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }
    }

    // Autoplay checkbox (sz=1: 14x14)
    Item {
        x: 267
        y: 173
        width: 66
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4
            color: root.autoplay ? root.cbFillChecked : root.cbFillUnchecked

            Canvas {
                id: autoCheck
                anchors.fill: parent
                visible: root.autoplay
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 10.0)
                    ctx.lineTo(10.8, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { autoCheck.requestPaint() }
                    function onAutoplayChanged() { autoCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            width: 48
            height: 14
            text: "autoplay"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.autoplay = !root.autoplay
        }
    }

    // Bottom Regions 4-column table (10,216 320x107)
    Item {
        x: 10
        y: 216
        width: 320
        height: 107

        Rectangle {
            anchors.fill: parent
            color: root.tableBg
            border.width: 0.5
            border.color: root.tableBorder
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                color: "transparent"
                border.width: 0.5
                border.color: root.tableBorderInner
            }
        }

        // Column headers
        Text { x: 11; y: 1; width: 110; height: 27; text: "Region +"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor; verticalAlignment: Text.AlignVCenter }
        Text { x: 130; y: 1; width: 74; height: 27; text: "Start"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor; verticalAlignment: Text.AlignVCenter }
        Text { x: 213; y: 1; width: 58; height: 27; text: "Duration"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor; verticalAlignment: Text.AlignVCenter }
        Text { x: 276; y: 1; width: 40; height: 27; text: "Loop"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelColor; verticalAlignment: Text.AlignVCenter }

        // Header vertical dividers (16pt header separator over full-height column gridline)
        Repeater {
            model: [124, 207, 270]
            delegate: Item {
                required property int modelData
                Rectangle { x: modelData; y: 1; width: 1; height: 27; color: root.gridEven }
                Rectangle { x: modelData; y: 7; width: 1; height: 16; color: root.dark ? "#464646" : "#cbcbcb" }
            }
        }

        // Header bottom hairline
        Rectangle { x: 1; y: 28; width: 318; height: 1; color: root.hdrLine }
        Rectangle { x: 1; y: 29; width: 318; height: 0.5; color: root.hdrLineSub }

        // Rows & gridlines (clipped inside 1..106)
        Item {
            x: 1; y: 29; width: 318; height: 77; clip: true
            // Alternating row backgrounds
            Rectangle { x: 0; y: 15; width: 318; height: 15; color: root.rowAlt }
            Rectangle { x: 0; y: 45; width: 318; height: 15; color: root.rowAlt }
            Rectangle { x: 0; y: 75; width: 318; height: 2; color: root.rowAlt }

            // Horizontal row gridlines
            Rectangle { x: 0; y: 14; width: 318; height: 1; color: root.gridEven }
            Rectangle { x: 0; y: 29; width: 318; height: 1; color: root.gridOdd }
            Rectangle { x: 0; y: 44; width: 318; height: 1; color: root.gridEven }
            Rectangle { x: 0; y: 59; width: 318; height: 1; color: root.gridOdd }
            Rectangle { x: 0; y: 74; width: 318; height: 1; color: root.gridEven }

            // Vertical column gridlines (matching even/odd row blend)
            Repeater {
                model: [123, 206, 269]
                delegate: Item {
                    required property int modelData
                    Rectangle { x: modelData; y: 0; width: 1; height: 15; color: root.gridEven }
                    Rectangle { x: modelData; y: 15; width: 1; height: 15; color: root.gridOdd }
                    Rectangle { x: modelData; y: 30; width: 1; height: 15; color: root.gridEven }
                    Rectangle { x: modelData; y: 45; width: 1; height: 15; color: root.gridOdd }
                    Rectangle { x: modelData; y: 60; width: 1; height: 15; color: root.gridEven }
                    Rectangle { x: modelData; y: 75; width: 1; height: 2; color: root.gridOdd }
                }
            }
        }
    }
}
