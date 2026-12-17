import QtQuick
import Ambrosia

// Music confirmation / ask-user dialog sheet, pixel-matched to macOS 26's
// AskUser.nib (490×178 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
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

    width: 490
    height: 178
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    // Hand-drawn 64x64 Music note app badge (20, 20)
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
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
        y: 22
        width: 378
        text: root.primaryText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 48
        width: 378
        text: root.explanationText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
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
            radius: 4
            color: root.checked
                 ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                 : (root.dark ? "#343434" : "#dedede")
            Canvas {
                visible: root.checked
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = root.dark ? "#e1e1e1" : "#1f1f1f";
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }

        Text {
            visible: root.checkLabel.length > 0
            x: 22
            y: 0
            text: root.checkLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.checked = !root.checked
        }
    }

    Text {
        x: 92
        y: 98
        width: 378
        text: root.timeoutText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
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
            text: "?"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 92
        y: 134
        width: 58.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.otherLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.otherClicked() }
    }

    Rectangle {
        x: 326
        y: 134
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 404
        y: 134
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.okLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
