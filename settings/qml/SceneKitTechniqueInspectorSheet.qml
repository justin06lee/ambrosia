// SceneKit Technique View HUD Inspector (macOS 27.3 SCNTechniqueView-win-481x454)
// 481x454 pt SceneKit render-technique HUD panel with close badge, Passes/Targets
// popups, viewport canvas area, and R|G|B|A channel segmented selector.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 481
    implicitHeight: 454
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string selectedPass: ""
    property string selectedTarget: ""
    property int channelIndex: -1 // 0=R, 1=G, 2=B, 3=A

    signal closeClicked()
    signal passMenuRequested()
    signal targetMenuRequested()
    signal channelSelected(int index)

    readonly property color bgColor: dark ? "#282828" : "#f0f0f0"
    readonly property color ctrlColor: dark ? "#3d3d3d" : "#e0e0e0"
    readonly property color textColor: dark ? "#e5e5e5" : "#4c4c4c"
    readonly property color segTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color dividerColor: dark ? "#747474" : "#afafaf"
    readonly property color closeBg: dark ? "#565656" : "#bbbbbb"

    onDarkChanged: {
        closeCanvas.requestPaint()
        chevPass.requestPaint()
        chevTarget.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top-left HUD close circle (x=6.5, y=8, d=8 -> centered at 10.5, 12)
    Canvas {
        id: closeCanvas
        x: 5; y: 6.5; width: 11; height: 11
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.closeBg
            ctx.beginPath()
            ctx.arc(5.5, 5.5, 4.0, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = root.bgColor
            ctx.lineWidth = 1.0
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(3.8, 3.8); ctx.lineTo(7.2, 7.2)
            ctx.moveTo(7.2, 3.8); ctx.lineTo(3.8, 7.2)
            ctx.stroke()
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closeClicked()
        }
    }

    // Centered HUD title
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -2.5
        y: 3
        text: "Technique View"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Medium
    }

    // Passes row
    Text {
        x: 18
        y: 43
        text: "Passes:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Rectangle {
        x: 62; y: 39.5; width: 193; height: 20; radius: 5
        color: root.ctrlColor

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedPass
            color: root.segTextColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        Canvas {
            id: chevPass
            x: parent.width - 15; y: 5; width: 9; height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.segTextColor
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.0); ctx.lineTo(4.5, 1.5); ctx.lineTo(7.0, 4.0)
                ctx.moveTo(2.0, 6.5); ctx.lineTo(4.5, 9.0); ctx.lineTo(7.0, 6.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.passMenuRequested()
        }
    }

    // Targets row
    Text {
        x: 293
        y: 43
        text: "Targets:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Rectangle {
        x: 342; y: 39.5; width: 119; height: 20; radius: 5
        color: root.ctrlColor

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedTarget
            color: root.segTextColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        Canvas {
            id: chevTarget
            x: parent.width - 15; y: 5; width: 9; height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.segTextColor
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.0); ctx.lineTo(4.5, 1.5); ctx.lineTo(7.0, 4.0)
                ctx.moveTo(2.0, 6.5); ctx.lineTo(4.5, 9.0); ctx.lineTo(7.0, 6.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.targetMenuRequested()
        }
    }

    // Bottom Channel segmented selector
    Text {
        x: 18
        y: 428
        text: "Channel:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Rectangle {
        x: 72; y: 425; width: 87; height: 20; radius: 5
        color: root.ctrlColor

        // Dividers at local x = 18, 36, 54 (global 90, 108, 126, y = 4..16 -> global 429..441)
        Repeater {
            model: [18, 36, 54]
            Rectangle {
                required property int modelData
                x: modelData; y: 4; width: 1; height: 12
                color: root.dividerColor
            }
        }

        // Segments: R (0..18), G (18..36), B (36..54), A (54..87)
        Repeater {
            model: [
                { lbl: "R", sx: 0, sw: 18 },
                { lbl: "G", sx: 18, sw: 18 },
                { lbl: "B", sx: 36, sw: 18 },
                { lbl: "A", sx: 54, sw: 33 }
            ]
            Item {
                required property int index
                required property var modelData
                x: modelData.sx; y: 0; width: modelData.sw; height: 20

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: modelData.lbl
                    color: root.segTextColor
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Normal
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.channelIndex = index
                        root.channelSelected(index)
                    }
                }
            }
        }
    }
}
