// macOS 27.3 Golden Gate Audio Unit AAC Converter Audition tab pane — pixel-matched to
// CoreAudioAUUI AppleAACConverter-Audition_t0i0-509x115 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 509
    implicitHeight: 115
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property int monitorIndex: 1 // 0 = Source, 1 = Encoded
    property bool leftClipped: false
    property bool rightClipped: false
    property bool detailsExpanded: false

    signal monitorChanged(int index)
    signal clipResetRequested()
    signal detailsToggled(bool expanded)
    signal helpRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    // Monitor label + Source | Encoded segmented control
    Text {
        x: 155
        y: 18
        text: "Monitor:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 213
        y: 13.5
        width: 144.5
        height: 24
        radius: 6
        color: root.dk ? "#363636" : "#efefef"

        Rectangle {
            x: root.monitorIndex === 0 ? 0 : 67
            y: 0
            width: root.monitorIndex === 0 ? 67 : 77.5
            height: 24
            radius: 6
            color: root.dk ? "#565656" : "#d6d6d6"
        }

        Item {
            x: 0
            y: 0
            width: 67
            height: 24
            Text {
                anchors.centerIn: parent
                text: "Source"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dk ? "#e5e5e5" : "#303030"
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.monitorIndex = 0
                    root.monitorChanged(0)
                }
            }
        }

        Item {
            x: 67
            y: 0
            width: 77.5
            height: 24
            Text {
                anchors.centerIn: parent
                text: "Encoded"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dk ? "#e5e5e5" : "#303030"
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.monitorIndex = 1
                    root.monitorChanged(1)
                }
            }
        }
    }

    // Clip Indicator label + 2 LED wells + Reset button
    Text {
        x: 120
        y: 45
        text: "Clip Indicator:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 213
        y: 44
        width: 55
        height: 16
        radius: 3
        color: root.leftClipped ? "#ff3b30" : (root.dk ? "#3e3e3e" : "#f1f1f1")
        border.width: 0.5
        border.color: root.leftClipped ? "#d70015" : (root.dk ? "#323232" : "#cecece")
        MouseArea {
            anchors.fill: parent
            onClicked: root.leftClipped = !root.leftClipped
        }
    }

    Rectangle {
        x: 276
        y: 44
        width: 55
        height: 16
        radius: 3
        color: root.rightClipped ? "#ff3b30" : (root.dk ? "#3e3e3e" : "#f1f1f1")
        border.width: 0.5
        border.color: root.rightClipped ? "#d70015" : (root.dk ? "#323232" : "#cecece")
        MouseArea {
            anchors.fill: parent
            onClicked: root.rightClipped = !root.rightClipped
        }
    }

    Rectangle {
        x: 339
        y: 43
        width: 50
        height: 20
        radius: 5
        color: resetMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Reset"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#e0e0e0" : "#1d1d1d"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: resetMa
            anchors.fill: parent
            onClicked: {
                root.leftClipped = false
                root.rightClipped = false
                root.clipResetRequested()
            }
        }
    }

    // Show Details disclosure
    Item {
        x: 20
        y: 82
        width: 100
        height: 20

        Canvas {
            id: discChev
            x: 3
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#808080" : "#bfbfbf"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.detailsExpanded) {
                    ctx.moveTo(1.0, 3.5); ctx.lineTo(4.0, 7.0); ctx.lineTo(7.0, 3.5)
                } else {
                    ctx.moveTo(2.0, 1.5); ctx.lineTo(6.0, 5.5); ctx.lineTo(2.0, 9.5)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { discChev.requestPaint() }
                function onDetailsExpandedChanged() { discChev.requestPaint() }
            }
        }

        Text {
            x: 21
            y: 3.5
            text: "Show Details"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.detailsExpanded = !root.detailsExpanded
                root.detailsToggled(root.detailsExpanded)
            }
        }
    }

    // Help circle button
    Rectangle {
        x: 465
        y: 80
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 14 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
