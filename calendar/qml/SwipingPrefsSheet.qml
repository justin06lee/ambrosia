import QtQuick
import Ambrosia

// Calendar swiping gesture threshold preferences sheet, pixel-matched to
// macOS 27.3's SwipingPrefWindow.nib (262×156 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string horizontalThreshold: "0.00"
    property string verticalThreshold: "0.00"
    property string lastGestureSpeed: "-"
    property string lastGestureType: "-"

    signal horizontalStepped(int delta)
    signal verticalStepped(int delta)

    width: 262
    height: 156
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color stepFill: dark ? "#3b3a3a" : "#efefef"

    component StepperCtrl: Item {
        id: sc
        property bool canStepDown: false
        signal up()
        signal down()
        width: 20
        height: 24

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.stepFill
            clip: true

            Rectangle {
                x: 0
                y: 12
                width: parent.width
                height: 12
                radius: 6
                visible: !sc.canStepDown
                color: root.dark ? "#2c2a2a" : "#f5f5f5"
                Rectangle {
                    x: 0; y: 0; width: parent.width; height: 6
                    color: parent.color
                }
            }

            Rectangle {
                x: 3
                y: 11.5
                width: parent.width - 6
                height: 1
                color: root.dark ? "#4c4a4a" : "#d5d5d5"
            }
        }

        Canvas {
            anchors.fill: parent
            property bool isDark: root.dark
            property bool canDown: sc.canStepDown
            onIsDarkChanged: requestPaint()
            onCanDownChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.strokeStyle = isDark ? "#eeeded" : "#6b6b6b";
                ctx.beginPath();
                ctx.moveTo(6.5, 8.5); ctx.lineTo(10, 4.5); ctx.lineTo(13.5, 8.5);
                ctx.stroke();
                ctx.strokeStyle = canDown
                    ? (isDark ? "#eeeded" : "#6b6b6b")
                    : (isDark ? "#6c6c6c" : "#a6a6a6");
                ctx.beginPath();
                ctx.moveTo(6.5, 15.5); ctx.lineTo(10, 19.5); ctx.lineTo(13.5, 15.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 12
            onClicked: sc.up()
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 12
            enabled: sc.canStepDown
            onClicked: sc.down()
        }
    }

    Text {
        x: 147.5 - implicitWidth
        y: 20.5
        text: "Horizontal Threshold:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 155
        y: 15
        width: 60
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.topMargin: 1
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.horizontalThreshold
            onTextEdited: root.horizontalThreshold = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    StepperCtrl {
        x: 222
        y: 16
        onUp: root.horizontalStepped(1)
        onDown: root.horizontalStepped(-1)
    }

    Text {
        x: 147.5 - implicitWidth
        y: 54.5
        text: "Vertical Threshold:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 155
        y: 49
        width: 60
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.topMargin: 1
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.verticalThreshold
            onTextEdited: root.verticalThreshold = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    StepperCtrl {
        x: 222
        y: 50
        onUp: root.verticalStepped(1)
        onDown: root.verticalStepped(-1)
    }

    Text {
        x: 147.5 - implicitWidth
        y: 96.5
        text: "Last Gesture Speed:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 156
        y: 96.5
        text: root.lastGestureSpeed
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 147.5 - implicitWidth
        y: 120.5
        text: "Last Gesture Type:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 156
        y: 120.5
        text: root.lastGestureType
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }
}
