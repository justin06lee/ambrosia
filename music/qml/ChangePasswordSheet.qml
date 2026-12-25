import QtQuick
import Ambrosia

// Music Change Password sheet (470x253 pt, measured offscreen from macOS 27.3
// Music.app PromptForPasswordOldNewVerifyPassword.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: ""
    property string subtitleText: ""
    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    property bool rememberChecked: true
    property string rememberLabel: ""
    property string otherLabel: "Other"
    property bool activeControls: true

    signal otherRequested()
    signal helpRequested()
    signal accepted(string oldPassword, string newPassword, string verifyPassword, bool remember)
    signal cancelled()

    implicitWidth: 470
    implicitHeight: 253
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryBg: activeControls ? "#017aff" : btnBg
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 17; y: 16; width: 64; height: 64
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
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
            x: 98; y: 16; width: 350
            text: root.headingText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Text {
            visible: root.subtitleText.length > 0
            x: 98; y: 40; width: 350
            text: root.subtitleText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }

        Text { x: 96; y: 70.5; width: 107; horizontalAlignment: Text.AlignRight; text: "Old Password:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Rectangle {
            x: 213; y: 65; width: 237; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.oldPassword; onTextEdited: root.oldPassword = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; clip: true
            }
        }

        Text { x: 96; y: 106.5; width: 107; horizontalAlignment: Text.AlignRight; text: "Password:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Rectangle {
            x: 213; y: 101; width: 237; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.newPassword; onTextEdited: root.newPassword = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; clip: true
            }
        }

        Text { x: 96; y: 142.5; width: 107; horizontalAlignment: Text.AlignRight; text: "Verify Password:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Rectangle {
            x: 213; y: 137; width: 237; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
                text: root.verifyPassword; onTextEdited: root.verifyPassword = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; clip: true
            }
        }

        Item {
            x: 100; y: 178; width: 260; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.rememberChecked ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.rememberChecked; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { visible: root.rememberLabel.length > 0; x: 22; y: 0.5; text: root.rememberLabel; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.rememberChecked = !root.rememberChecked }
        }

        Rectangle {
            x: 18.5; y: 210.5; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "?"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: root.helpRequested() }
        }

        Rectangle {
            x: 100; y: 209; width: 58.5; height: 24; radius: 7
            color: othMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.otherLabel; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: othMa; anchors.fill: parent; onClicked: root.otherRequested() }
        }

        Rectangle {
            x: 229.5; y: 209; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 317.5; y: 209; width: 132.5; height: 24; radius: 7
            color: okMa.pressed ? (root.activeControls ? "#0066d6" : root.btnPressed) : root.primaryBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Change Password"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.oldPassword, root.newPassword, root.verifyPassword, root.rememberChecked) }
        }
    }
}
