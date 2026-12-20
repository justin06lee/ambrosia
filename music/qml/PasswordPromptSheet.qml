import QtQuick
import Ambrosia

// Music Password Prompt sheet (470x183 pt, measured offscreen from macOS 27.3
// Music.app PromptForPasswordOnlyPassword.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: ""
    property string subtitleText: ""
    property string password: ""
    property bool rememberChecked: true
    property string rememberLabel: ""
    property string otherLabel: "Other"
    property bool activeControls: true

    signal otherRequested()
    signal helpRequested()
    signal accepted(string password, bool remember)
    signal cancelled()

    implicitWidth: 470
    implicitHeight: 183
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4846" : "#dcdcdc"
    readonly property color primaryBg: activeControls ? "#017aff" : btnBg
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#303030")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 17; y: 16; width: 64; height: 64
            onPaint: {
                var c = getContext("2d"); c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                var g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        Text {
            visible: root.headingText.length > 0
            x: 101; y: 16; width: 350
            text: root.headingText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; renderType: Text.NativeRendering
        }
        Text {
            visible: root.subtitleText.length > 0
            x: 101; y: 40; width: 350
            text: root.subtitleText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }

        Text {
            x: 101; y: 73; width: 66
            horizontalAlignment: Text.AlignRight
            text: "Password:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Secure password field (175, 68, 278x26, r=6)
        Rectangle {
            x: 175; y: 68; width: 278; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                text: root.password
                onTextEdited: root.password = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering; clip: true
            }
        }

        // Remember checkbox (103, 108)
        Item {
            x: 103; y: 108; width: 260; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.rememberChecked ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.rememberChecked; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text {
                visible: root.rememberLabel.length > 0
                x: 22; y: 0; text: root.rememberLabel; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.rememberChecked = !root.rememberChecked }
        }

        // Help circle (20, 137, 24x24, r=12)
        Rectangle {
            x: 20; y: 137; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "?"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: 500; renderType: Text.NativeRendering }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: root.helpRequested() }
        }

        Rectangle {
            x: 103; y: 139; width: 58.5; height: 24; radius: 6
            color: othMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: root.otherLabel; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: othMa; anchors.fill: parent; onClicked: root.otherRequested() }
        }

        Rectangle {
            x: 292.5; y: 139; width: 66; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 379; y: 139; width: 74; height: 24; radius: 6
            color: okMa.pressed ? (root.activeControls ? "#0066d6" : root.btnPressed) : root.primaryBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.password, root.rememberChecked) }
        }
    }
}
