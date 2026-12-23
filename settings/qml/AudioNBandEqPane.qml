// AudioNBandEqPane.qml — macOS 27.3 CoreAudio 16-Band Parametric N-Band Equalizer editor
// Nib: CoreAudioAUUI.bundle/NBandEQView.nib (529x646)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 529
    implicitHeight: 646
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property int zoomPercent: 100
    property int bandCount: 1
    property real globalGain: 0.796

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color bandLabelColor: dark ? "#1d1d1d" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color sliderLeft: dark ? "#565454" : "#c5c5c5"
    readonly property color sliderRight: dark ? "#393838" : "#e6e6e6"

    color: bgColor

    component MiniField: Canvas {
        id: mf
        width: 52; height: 22
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 51.0, 21.0, 4.5, 4.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { mf.requestPaint() }
        }
    }

    component MiniPopUp: Rectangle {
        id: mp
        property string currentText: ""
        height: 16; radius: 4.5
        color: root.btnFill

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: mp.currentText
            font.family: Theme.uiFont
            font.pixelSize: 9
            color: root.controlTextColor
        }

        Canvas {
            x: parent.width - 13
            y: 3
            width: 8; height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 3.6)
                ctx.lineTo(4.0, 1.4)
                ctx.lineTo(6.2, 3.6)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.8, 6.4)
                ctx.lineTo(4.0, 8.6)
                ctx.lineTo(6.2, 6.4)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }
    }

    // Header
    Text {
        x: 194; y: 6; width: 141
        horizontalAlignment: Text.AlignHCenter
        text: "N-Band Equalizer"
        font.family: Theme.uiFont
        font.pixelSize: 17
        color: root.labelColor
    }

    // (...) v action menu
    Rectangle {
        x: 379.5; y: 9; width: 44; height: 20; radius: 5.5
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.fillStyle = root.controlTextColor
                ctx.lineWidth = 1.15
                // Ellipsis circle on left
                ctx.beginPath()
                ctx.arc(13.0, 10.0, 5.2, 0, Math.PI * 2)
                ctx.stroke()
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(13.0 + i * 2.5, 10.0, 0.85, 0, Math.PI * 2)
                    ctx.fill()
                }
                // Down chevron on right
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.lineWidth = 1.3
                ctx.beginPath()
                ctx.moveTo(30.0, 8.6)
                ctx.lineTo(32.8, 11.4)
                ctx.lineTo(35.6, 8.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }
    }

    // - 100% + zoom controls
    Rectangle {
        x: 431.5; y: 9; width: 22; height: 20; radius: 5.5
        color: minusMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "-"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.controlTextColor
        }
        MouseArea {
            id: minusMa
            anchors.fill: parent
            onClicked: root.zoomPercent = Math.max(50, root.zoomPercent - 25)
        }
    }

    Text {
        x: 453.5; y: 12; width: 33.5
        horizontalAlignment: Text.AlignHCenter
        text: root.zoomPercent + "%"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Rectangle {
        x: 487; y: 9; width: 22; height: 20; radius: 5.5
        color: plusMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "+"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.controlTextColor
        }
        MouseArea {
            id: plusMa
            anchors.fill: parent
            onClicked: root.zoomPercent = Math.min(200, root.zoomPercent + 25)
        }
    }

    // Parameter Values heading
    Text {
        x: 207.5; y: 198; width: 114
        horizontalAlignment: Text.AlignHCenter
        text: "Parameter Values"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Band Count + Global Gain slider + dB field
    Text {
        x: 27; y: 226; width: 58.5
        horizontalAlignment: Text.AlignRight
        text: "Band Count:"
        font.family: Theme.uiFont
        font.pixelSize: 9
        color: root.labelColor
    }

    MiniPopUp {
        x: 91.5; y: 224; width: 46
        currentText: String(root.bandCount)
    }

    Text {
        x: 143.5; y: 226; width: 55
        text: "Global Gain"
        font.family: Theme.uiFont
        font.pixelSize: 9
        color: root.labelColor
    }

    // Global Gain slider (x=204.5, y=226, w=221.5, h=12; thumb at x=368, y=226, w=16, h=12)
    Item {
        x: 204.5; y: 226; width: 221.5; height: 12
        Rectangle {
            x: 0; y: 4; width: parent.width; height: 4; radius: 2
            color: root.sliderRight
        }
        Rectangle {
            x: 0; y: 4
            width: Math.max(4, Math.min(parent.width, (parent.width - 16) * root.globalGain + 8))
            height: 4; radius: 2
            color: root.sliderLeft
        }
        Rectangle {
            x: (parent.width - 16) * root.globalGain
            y: 0; width: 16; height: 12; radius: 6
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }
    }

    MiniField { x: 433; y: 221 }

    Text {
        x: 486; y: 226.5; width: 16
        horizontalAlignment: Text.AlignRight
        text: "dB"
        font.family: Theme.uiFont
        font.pixelSize: 9
        color: root.labelColor
    }

    // 16 Band rows (y = 256 + index * 23)
    Repeater {
        model: 16
        Item {
            id: bandRow
            property bool bandEnabled: true
            x: 0
            y: 256 + index * 23
            width: 529; height: 20

            Rectangle {
                x: 29; y: 4; width: 12; height: 12; radius: 3
                color: bandRow.bandEnabled ? root.chkOnFill : root.chkOffFill
                Canvas {
                    anchors.fill: parent
                    visible: bandRow.bandEnabled
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = root.chkMark
                        ctx.lineWidth = 1.5
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(2.9, 6.2)
                        ctx.lineTo(5.1, 8.6)
                        ctx.lineTo(9.1, 3.5)
                        ctx.stroke()
                    }
                    Connections {
                        target: root
                        function onDarkChanged() { parent.requestPaint() }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: bandRow.bandEnabled = !bandRow.bandEnabled
                }
            }

            Text {
                x: 43; y: 4; width: 39.5
                text: "Band " + (index + 1)
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.bandLabelColor
            }

            Text {
                x: 86.5; y: 4; width: 28.5
                horizontalAlignment: Text.AlignRight
                text: "Type:"
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.bandLabelColor
            }

            MiniPopUp {
                x: 117; y: 2; width: 106
                currentText: "Parametric"
            }

            Text {
                x: 229; y: 4; width: 27
                horizontalAlignment: Text.AlignRight
                text: "Freq:"
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.bandLabelColor
            }
            MiniField { x: 257; y: -1 }

            Text {
                x: 314; y: 4; width: 33
                horizontalAlignment: Text.AlignRight
                text: "Width:"
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.bandLabelColor
            }
            MiniField { x: 348; y: -1 }

            Text {
                x: 405; y: 4; width: 27
                horizontalAlignment: Text.AlignRight
                text: "Gain:"
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.bandLabelColor
            }
            MiniField { x: 433; y: -1 }

            Text {
                x: 486; y: 4; width: 16
                horizontalAlignment: Text.AlignRight
                text: "dB"
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.bandLabelColor
            }
        }
    }
}
