import QtQuick
import Ambrosia

// Music confirmation / ask-user dialog sheet, pixel-matched to macOS 27.3's
// AskUser.nib (490×178 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string primaryText: "Primary"
    property string explanationText: "Explanation"
    property string checkLabel: ""
    property bool checked: true
    property string timeoutText: "Timeout"
    property string otherLabel: "Other"
    property string cancelLabel: "Cancel"
    property string okLabel: "OK"

    signal helpClicked()
    signal otherClicked()
    signal cancelled()
    signal accepted()

    implicitWidth: 490
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color chkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    // Hand-drawn 64x64 Music note app badge (20, 20)
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            const bg = c.createLinearGradient(0, 6, 0, 58);
            bg.addColorStop(0, "#ffffff");
            bg.addColorStop(1, "#ebebeb");
            c.fillStyle = bg;
            c.beginPath();
            c.roundedRect(6, 6, 52, 52, 12, 12);
            c.fill();
            c.fillStyle = "#181818";
            c.beginPath();
            c.moveTo(25, 19);
            c.lineTo(44, 14);
            c.lineTo(44, 21);
            c.lineTo(25, 26);
            c.closePath();
            c.fill();
            c.fillRect(25, 21, 3, 22);
            c.fillRect(41, 16, 3, 22);
            c.beginPath(); c.ellipse(17, 40, 11, 8); c.fill();
            c.beginPath(); c.ellipse(33, 35, 11, 8); c.fill();
        }
    }

    Text {
        x: 92
        y: 22.5
        width: 378
        text: root.primaryText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 48.5
        width: 378
        text: root.explanationText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Item {
        x: 92
        y: 72
        width: 378
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                visible: root.checked
                anchors.fill: parent
                property color tick: root.chkMark
                onTickChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = tick;
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
            }
        }

        Text {
            visible: root.checkLabel.length > 0
            x: 22
            y: 0.5
            text: root.checkLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.checked = !root.checked
        }
    }

    Text {
        x: 92
        y: 98.5
        width: 378
        text: root.timeoutText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 134
        width: 24
        height: 24
        radius: 12
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 92
        y: 134
        width: 58.5
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.otherLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.otherClicked() }
    }

    Rectangle {
        x: 326
        y: 134
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.cancelLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 404
        y: 134
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.okLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
