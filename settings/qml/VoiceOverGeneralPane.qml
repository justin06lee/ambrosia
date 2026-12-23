import QtQuick
import Ambrosia

// VoiceOver Utility General pane, pixel-matched to macOS 27.3
// VoiceOver Utility GeneralView.nib (598×475 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 598
    implicitHeight: 475
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool recoveryMode: true
    property string loginGreeting: ""
    property bool showWelcomeDialog: true
    property bool portablePreferencesOn: false
    property bool allowAppleScript: false

    signal setUpPortableClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color chkLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Recovery mode info card (44.5,40 509×66, radius 10)
    Rectangle {
        visible: root.recoveryMode
        x: 44.5; y: 40; width: 509; height: 66; radius: 10
        color: root.cardFill

        // Warning triangle (53.5,53.5 30×27 -> local 9,13.5)
        Canvas {
            id: warnTri
            x: 9; y: 13.5; width: 30; height: 27
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.fillStyle = root.dark ? "#ffd600" : "#ffcc00"
                ctx.beginPath()
                ctx.moveTo(15, 2.5)
                ctx.quadraticCurveTo(17.2, 2.5, 18.2, 4.5)
                ctx.lineTo(27.6, 21.5)
                ctx.quadraticCurveTo(28.8, 23.8, 26.2, 24.5)
                ctx.lineTo(3.8, 24.5)
                ctx.quadraticCurveTo(1.2, 23.8, 2.4, 21.5)
                ctx.lineTo(11.8, 4.5)
                ctx.quadraticCurveTo(12.8, 2.5, 15, 2.5)
                ctx.closePath(); ctx.fill()
                // Exclamation mark
                ctx.fillStyle = "#ffffff"
                ctx.beginPath()
                ctx.roundedRect(13.8, 9.2, 2.4, 8.6, 1.2, 1.2)
                ctx.fill()
                ctx.beginPath()
                ctx.arc(15, 20.8, 1.4, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        Text {
            x: 48; y: 12; width: 453; height: 42
            text: "VoiceOver is in Recovery mode with default preferences temporarily active. Use VoiceOver Utility to change preferences, as needed, then restart VoiceOver to exit Recovery mode."
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
            wrapMode: Text.WordWrap; lineHeight: 1.22
        }
    }

    Text {
        x: 44.5; y: 122; width: 260; height: 16
        text: "Speak the following greeting after login:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Multiline greeting field (outer border 1pt outside 44.5,146 509×71)
    Rectangle {
        x: 43.5; y: 145; width: 511; height: 73; radius: 7
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        TextEdit {
            anchors.fill: parent; anchors.margins: 6
            text: root.loginGreeting; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            wrapMode: TextEdit.WordWrap
            onTextChanged: root.loginGreeting = text
        }
    }

    // Display welcome dialog checkbox (checked by default)
    Item {
        x: 92.5; y: 233; width: 413; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showWelcomeDialog ? root.chkOn : root.chkOff
            Canvas {
                id: welChk
                visible: root.showWelcomeDialog
                anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Display welcome dialog when VoiceOver starts"
            color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showWelcomeDialog = !root.showWelcomeDialog }
    }

    // Separator 1 (44.5, 264.5 509×1)
    Rectangle { x: 44.5; y: 264.5; width: 509; height: 1; color: root.sepColor }

    // Portable Preferences section
    Text {
        x: 111.5; y: 282; width: 200; height: 16
        text: root.portablePreferencesOn ? "Portable Preferences: On" : "Portable Preferences: Off"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 92.5; y: 304; width: 264.5; height: 28
        text: "Portable Preferences let you take your VoiceOver preferences with you wherever you go."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap; lineHeight: 1.22
    }
    Rectangle {
        x: 430; y: 282; width: 75.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Set Up…"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setUpPortableClicked() }
    }

    // Separator 2 (44.5, 347.5 509×1)
    Rectangle { x: 44.5; y: 347.5; width: 509; height: 1; color: root.sepColor }

    // Allow AppleScript checkbox
    Item {
        x: 92.5; y: 365; width: 323; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.allowAppleScript ? root.chkOn : root.chkOff
            Canvas {
                id: asChk
                visible: root.allowAppleScript
                anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Allow VoiceOver to be controlled with AppleScript"
            color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allowAppleScript = !root.allowAppleScript }
    }
}
