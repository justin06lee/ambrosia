import QtQuick
import Ambrosia

// Open Image Sequence options pane, pixel-matched to macOS 27.3
// QuickTime Player.app MGOpenImageSequenceOptionsView.nib (290×141 pt).
Rectangle {
    id: root

    implicitWidth: 290
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string resolution: ""
    property string frameRate: ""
    property string encodeFor: ""

    signal cancelClicked()
    signal openClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk

    Repeater {
        model: [
            { y: 12, label: "Resolution:", val: root.resolution },
            { y: 43, label: "Frame Rate:", val: root.frameRate },
            { y: 74, label: "Encode For:", val: root.encodeFor }
        ]
        Item {
            x: 0; y: modelData.y; width: root.width; height: 24
            Text {
                x: 10.5; y: 4.5; width: 77; height: 16
                text: modelData.label; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                x: 98; y: 0; width: 177; height: 24; radius: 6; color: root.ctrlFill
                Text {
                    x: 12; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.val; color: root.btnInk
                    font.family: Theme.uiFont; font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                Canvas {
                    x: parent.width - 18; y: 6; width: 12; height: 12
                    property bool darkMode: root.dark
                    onDarkModeChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                        ctx.strokeStyle = darkMode ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                        ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
                    }
                }
            }
        }
    }

    Rectangle {
        x: 133; y: 105; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text {
            anchors.centerIn: parent; text: "Cancel"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 209; y: 105; width: 66; height: 24; radius: 6; color: root.primaryFill
        Text {
            anchors.centerIn: parent; text: "Open"; color: root.primaryInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openClicked() }
    }
}
