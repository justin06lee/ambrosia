import QtQuick
import Ambrosia

// ColorSync Utility ICC mBA/mAB LUT Tag tabbed inspector pane (MbaTag.nib, 656x460).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 656
    implicitHeight: 460
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property int selectedTab: 0
    property var channels: ["channel", "Red", "Green", "Blue"]
    property int currentChannelIndex: 0
    property bool showSelectedTabLabel: true

    signal tabSelected(int index, string label)
    signal channelSelected(int index, string label)

    readonly property var tabs: [
        { label: "In Curves",     x: 0.0,   w: 84.0,  cx: 42.25 },
        { label: "Matrix",        x: 84.0,  w: 71.0,  cx: 119.25 },
        { label: "Matrix Curves", x: 155.0, w: 109.0, cx: 209.25 },
        { label: "Table",         x: 264.0, w: 65.0,  cx: 296.25 },
        { label: "Out Curves",    x: 329.0, w: 94.0,  cx: 375.5 },
        { label: "3D",            x: 423.0, w: 47.5,  cx: 447.75 }
    ]

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color boxBorder: dk ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dk ? "#363434" : "#f4f4f4"
    readonly property color segTrack: dk ? "#353333" : "#ebebeb"
    readonly property color segActiveFill: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Tab view bordered container (x=20..636, y=22..440, 1px outer + 1px inner nested rim)
    Rectangle {
        x: 20
        y: 22
        width: 616
        height: 418
        radius: 6
        color: root.boxBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 5.5
            color: root.boxBorderInner

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 5
                color: root.boxFill
            }
        }
    }

    // Top 6-segment NSTabViewSegmentedControl (x=93, y=10.5, w=470.5, h=24)
    Rectangle {
        id: segTrackBar
        x: 93
        y: 10.5
        width: 470.5
        height: 24
        radius: 6
        color: root.segTrack

        // Active tab capsule pill
        Rectangle {
            readonly property var cur: root.tabs[root.selectedTab] || root.tabs[0]
            x: root.selectedTab === 0 ? 2.5 : (cur.x + 2)
            y: 2
            width: root.selectedTab === 0 ? 79.5 : (cur.w - 4)
            height: 20
            radius: 5
            color: root.segActiveFill
        }

        Repeater {
            model: root.tabs

            Item {
                x: modelData.x
                y: 0
                width: modelData.w
                height: 24

                Text {
                    x: modelData.cx - modelData.x - implicitWidth / 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    visible: index !== root.selectedTab || root.showSelectedTabLabel
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textControl
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedTab = index
                        root.tabSelected(index, modelData.label)
                    }
                }
            }
        }
    }

    // Tab content header (In Curves / Out Curves / Matrix Curves)
    Text {
        x: 209
        y: 49
        height: 16
        text: root.selectedTab === 4 ? "Graph output curves of:"
            : root.selectedTab === 2 ? "Graph matrix curves of:"
            : "Graph input curves of:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 352
        y: 45
        width: 95
        height: 24
        radius: 6
        color: popMa.pressed
            ? (root.dk ? "#4c4b4b" : "#d6d6d6")
            : (root.dk ? "#3b3939" : "#e4e4e4")

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.channels[root.currentChannelIndex] || "channel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: popChev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2)
                ctx.lineTo(5.5, 1.1)
                ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8)
                ctx.lineTo(5.5, 9.9)
                ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: {
                root.currentChannelIndex = (root.currentChannelIndex + 1) % root.channels.length
                root.channelSelected(root.currentChannelIndex, root.channels[root.currentChannelIndex])
            }
        }
    }

    // Curve / 3D plot container (matches nib NSView at 158, 77, 340x340)
    Item {
        id: plotHost
        x: 158
        y: 77
        width: 340
        height: 340
    }
}
