import QtQuick
import Ambrosia

// Music set/verify password prompt sheet, pixel-matched to macOS 27.3's
// PromptForPasswordPasswordVerifyPassword.nib (473×219 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string heading: ""
    property string detail: ""
    property string password: ""
    property string verifyPassword: ""
    property bool rememberChecked: true

    signal helpClicked()
    signal otherClicked()
    signal cancelled()
    signal accepted(string password, string verify)

    width: 473
    height: 219
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color accentBlue: "#017aff"
    readonly property color chkOn: activeControls ? "#017aff" : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Canvas {
        x: 17
        y: 16
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#48b6ee";
            c.beginPath(); c.roundedRect(0.5, 7.5, 24, 12, 3.5, 3.5); c.fill();
            c.beginPath(); c.roundedRect(0.5, 11.5, 63, 47, 5, 5); c.fill();
            const g = c.createLinearGradient(0, 16.5, 0, 58.5);
            g.addColorStop(0, "#6ed2fb");
            g.addColorStop(1, "#3baee9");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(0.5, 16.5, 63, 42, 5, 5); c.fill();
        }
    }

    Text {
        x: 202.5 - implicitWidth
        y: 73
        text: "Password:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 212.5
        y: 68
        width: 241.5
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Text {
        x: 202.5 - implicitWidth
        y: 109
        text: "Verify Password:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 212.5
        y: 104
        width: 241.5
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextEdited: root.verifyPassword = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 103
        y: 144
        width: 16
        height: 16
        radius: 4.5
        color: root.rememberChecked ? root.chkOn : root.chkOff
        Canvas {
            visible: root.rememberChecked
            anchors.fill: parent
            property color g: root.chkGlyph
            onGChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = g;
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
        MouseArea { anchors.fill: parent; onClicked: root.rememberChecked = !root.rememberChecked }
    }

    Rectangle {
        x: 20
        y: 175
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
        x: 103
        y: 175
        width: 58.5
        height: 24
        radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Other"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.otherClicked() }
    }

    Rectangle {
        x: 229.5
        y: 175
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 320.5
        y: 175
        width: 132.5
        height: 24
        radius: 7
        color: root.activeControls ? root.accentBlue : root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Change Password"
            color: root.activeControls ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.password, root.verifyPassword) }
    }
}
