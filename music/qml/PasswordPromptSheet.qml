import QtQuick
import Ambrosia

// Music Password Prompt sheet (473x183 pt, measured offscreen from macOS 27.3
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
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryBg: activeControls ? "#017aff" : btnBg
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color chkOn: activeControls ? "#017aff" : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 17; y: 16; width: 64; height: 64
            onPaint: {
                const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(0.5, 7.5, 24, 12, 3.5, 3.5); c.fill();
                c.beginPath(); c.roundedRect(0.5, 11.5, 63, 47, 5, 5); c.fill();
                const g = c.createLinearGradient(0, 16.5, 0, 58.5);
                g.addColorStop(0, "#6ed2fb"); g.addColorStop(1, "#3baee9");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(0.5, 16.5, 63, 42, 5, 5); c.fill();
            }
        }

        Text {
            visible: root.headingText.length > 0
            x: 101; y: 16; width: 350
            text: root.headingText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Text {
            visible: root.subtitleText.length > 0
            x: 101; y: 40; width: 350
            text: root.subtitleText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }

        Text {
            x: 164.5 - implicitWidth; y: 73
            text: "Password:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Secure password field (174, 68, 280x26, r=7)
        Rectangle {
            x: 174; y: 68; width: 280; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: root.password
                onTextEdited: root.password = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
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
                        const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text {
                visible: root.rememberLabel.length > 0
                x: 22; y: 0; text: root.rememberLabel; color: root.ink
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.rememberChecked = !root.rememberChecked }
        }

        // Help circle (20, 137, 24x24, r=12)
        Rectangle {
            x: 20; y: 137; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "?"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: 500; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: root.helpRequested() }
        }

        Rectangle {
            x: 103; y: 139; width: 58.5; height: 24; radius: 7
            color: othMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.otherLabel; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: othMa; anchors.fill: parent; onClicked: root.otherRequested() }
        }

        Rectangle {
            x: 292.5; y: 139; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 379; y: 139; width: 74; height: 24; radius: 7
            color: okMa.pressed ? (root.activeControls ? "#0066d6" : root.btnPressed) : root.primaryBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.password, root.rememberChecked) }
        }
    }
}
