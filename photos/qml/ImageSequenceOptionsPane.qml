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
                x: 11; y: 4.5; width: 77; height: 16
                text: modelData.label; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                x: 98; y: 0; width: 177; height: 24; radius: 7; color: root.ctrlFill
                Text {
                    x: 12; anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: modelData.val; color: root.btnInk
                    font.family: Theme.uiFont; font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                Canvas {
                    x: parent.width - 20; y: 4.5; width: 12; height: 15
                    property bool darkMode: root.dark
                    onDarkModeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d"); if (!ctx) return; ctx.reset();
                        ctx.strokeStyle = darkMode ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                        ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                        ctx.stroke();
                    }
                }
            }
        }
    }

    Rectangle {
        x: 133; y: 105; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text {
            anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 209; y: 105; width: 66; height: 24; radius: 7; color: root.primaryFill
        Text {
            anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Open"; color: root.primaryInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openClicked() }
    }
}
