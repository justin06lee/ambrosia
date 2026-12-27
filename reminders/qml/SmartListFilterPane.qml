import QtQuick
import Ambrosia

// Reminders Custom Smart List filter editor pane, pixel-matched to macOS 27.3's
// TTRMListDetailFilterEditorViewController.storyboardc (450×138 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool embedded: false
    property bool menuOpen: false
    property var matchModes: ["all", "any"]
    property int matchIndex: 0

    signal matchModeChanged(string mode)

    implicitWidth: 450
    implicitHeight: embedded ? 36 : 138
    width: implicitWidth
    height: implicitHeight
    color: embedded ? "transparent" : (dark ? "#242222" : "#ffffff")

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 0
        y: 12.5
        text: "Include reminders matching"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        objectName: "smartMatchPopup"
        x: 176.5
        y: 8
        width: 69
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.matchModes[root.matchIndex] || "all"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 18.5
            y: 6
            width: 10
            height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2, 4.5);
                ctx.lineTo(5, 1.5);
                ctx.lineTo(8, 4.5);
                ctx.moveTo(2, 7.5);
                ctx.lineTo(5, 10.5);
                ctx.lineTo(8, 7.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.matchNib) {
                    root.matchIndex = (root.matchIndex + 1) % root.matchModes.length;
                    root.matchModeChanged(root.matchModes[root.matchIndex]);
                } else {
                    root.menuOpen = !root.menuOpen;
                }
            }
        }
    }

    Text {
        x: 253.5
        y: 12.5
        text: "of the following filters:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        objectName: "smartMatchMenu"
        visible: root.menuOpen && !root.matchNib
        x: 176.5
        y: 34
        width: 84
        height: matchMenuCol.implicitHeight + 8
        radius: 7
        z: 20
        color: root.dark ? "#323030" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#4b4949" : "#d8d8d8"

        Column {
            id: matchMenuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 4
            spacing: 1
            Repeater {
                model: root.matchModes
                Rectangle {
                    required property string modelData
                    required property int index
                    objectName: "smartMatchOpt_" + modelData
                    width: parent.width
                    height: 22
                    radius: 5
                    color: mOptMa.containsMouse ? Theme.accent.bg : "transparent"
                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.matchIndex === parent.index ? "✓" : ""
                        color: mOptMa.containsMouse ? "#ffffff" : root.ctrlInk
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        renderType: Text.NativeRendering
                    }
                    Text {
                        x: 22
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData
                        color: mOptMa.containsMouse ? "#ffffff" : root.ctrlInk
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: mOptMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.menuOpen = false;
                            if (!root.embedded)
                                root.matchIndex = parent.index;
                            root.matchModeChanged(parent.modelData);
                        }
                    }
                }
            }
        }
    }
}
