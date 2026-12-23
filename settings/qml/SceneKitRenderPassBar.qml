import QtQuick
import Ambrosia

// SceneKit Render Pass Inspector bar (SCNKitRenderPassView-view-620x413, 620x413pt).
// Measured against macOS 27.3 SceneKit SCNKitRenderPassView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 620
    implicitHeight: 413
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string selectedPass: ""
    property string selectedTarget: ""
    property int activeChannel: -1    // 0=R, 1=G, 2=B, 3=A
    property real depthCoef: 0.0

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color trackFill: dark ? "#393838" : "#e6e6e6"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 17
        height: 17
        verticalAlignment: Text.AlignVCenter
        text: "Passes:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Passes popup
    Rectangle {
        x: 72
        y: 14
        width: 88
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedPass
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: passesChevron
            x: 68
            y: 5
            width: 12
            height: 14
            property color col: root.btnText
            onColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = col;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 167
        y: 16
        height: 17
        verticalAlignment: Text.AlignVCenter
        text: "Targets:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Targets popup
    Rectangle {
        x: 226
        y: 13
        width: 119
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedTarget
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: targetsChevron
            x: 99
            y: 5
            width: 12
            height: 14
            property color col: root.btnText
            onColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = col;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                ctx.stroke();
            }
        }
    }

    // R | G | B | A segmented control
    Rectangle {
        x: 352
        y: 14
        width: 134
        height: 24
        radius: 6
        color: root.btnFill

        Repeater {
            model: [
                { label: "R", x: 0, w: 32 },
                { label: "G", x: 32, w: 32 },
                { label: "B", x: 64, w: 32 },
                { label: "A", x: 96, w: 38 }
            ]
            Item {
                x: modelData.x
                y: 0
                width: modelData.w
                height: 24
                Rectangle {
                    visible: index > 0
                    x: 0
                    y: 5
                    width: 1
                    height: 14
                    color: root.segDivider
                }
                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: root.btnText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.activeChannel = (root.activeChannel === index ? -1 : index)
                }
            }
        }
    }

    Text {
        x: 525
        y: 2
        height: 17
        verticalAlignment: Text.AlignVCenter
        text: "Depth Coef:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Compact horizontal slider
    Item {
        x: 493
        y: 18
        width: 119
        height: 15

        Rectangle {
            x: 0
            y: 5.5
            width: parent.width
            height: 4
            radius: 2
            color: root.trackFill
        }

        Rectangle {
            x: (parent.width - width) * root.depthCoef
            y: 0.75
            width: 18
            height: 13.5
            radius: 6.75
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(e) { root.depthCoef = Math.max(0, Math.min(1, (e.x - 9) / (width - 18))) }
            onPositionChanged: function(e) { if (pressed) root.depthCoef = Math.max(0, Math.min(1, (e.x - 9) / (width - 18))) }
        }
    }
}
