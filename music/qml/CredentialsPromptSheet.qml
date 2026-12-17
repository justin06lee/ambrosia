import QtQuick
import Ambrosia

// Music username + password credentials prompt sheet, pixel-matched to
// macOS 26's PromptForPasswordUserNamePassword.nib (473×212 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: ""
    property string detail: ""
    property string userName: ""
    property string password: ""
    property bool rememberChecked: true

    signal helpClicked()
    signal otherClicked()
    signal cancelled()
    signal accepted(string name, string password)

    width: 473
    height: 212
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Canvas {
        x: 17
        y: 16
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#48b6ee";
            c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
            c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
            const g = c.createLinearGradient(0, 17, 0, 56);
            g.addColorStop(0, "#6ed2fb");
            g.addColorStop(1, "#3baee9");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
        }
    }

    Text {
        x: 165 - implicitWidth
        y: 68
        text: "Name:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 174
        y: 63
        width: 280
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            onTextEdited: root.userName = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Text {
        x: 165 - implicitWidth
        y: 102
        text: "Password:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 174
        y: 97
        width: 280
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.password
            onTextEdited: root.password = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 103
        y: 137
        width: 16
        height: 16
        radius: 4
        color: root.rememberChecked
             ? (root.dark ? "#3e3e3e" : "#d4d4d4")
             : (root.dark ? "#343434" : "#dedede")
        Canvas {
            visible: root.rememberChecked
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
        MouseArea { anchors.fill: parent; onClicked: root.rememberChecked = !root.rememberChecked }
    }

    Rectangle {
        x: 20
        y: 168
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
        x: 103
        y: 168
        width: 58.5
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Other"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.otherClicked() }
    }

    Rectangle {
        x: 301
        y: 168
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 379
        y: 168
        width: 74
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.userName, root.password) }
    }
}
