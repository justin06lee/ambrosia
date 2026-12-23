import QtQuick
import Ambrosia

// Safari Web App Privacy Settings pane (WebAppPrivacyPreferences, 774x205pt).
// Measured against macOS 27.3 Golden Gate Safari WebAppPrivacyPreferences in Dark and Light modes.
Item {
    id: root
    implicitWidth: 774
    implicitHeight: 205
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal privacySettingsRequested()
    signal clearWebsiteDataRequested()
    signal notificationSettingsRequested()
    signal helpRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardBtnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardBtnPress: dark ? "#464444" : "#d8d8d8"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#424040" : "#dedede"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Privacy & Security callout card
    Rectangle {
        x: 134.5
        y: 20
        width: 505
        height: 99
        radius: 10
        color: root.cardFill

        // Blue Privacy hand badge
        Rectangle {
            x: 20.5
            y: 21
            width: 45
            height: 45
            radius: 9
            color: "#007aff"

            Canvas {
                id: handCanvas
                anchors.fill: parent
                property color cutCol: root.cardFill
                onCutColChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = cutCol;
                    // Four upright fingers (pinky, ring, middle, index)
                    ctx.beginPath();
                    ctx.roundedRect(11.5, 11.0, 3.2, 16.0, 1.6, 1.6);
                    ctx.roundedRect(16.0, 7.5, 3.4, 19.0, 1.7, 1.7);
                    ctx.roundedRect(20.6, 6.5, 3.4, 20.0, 1.7, 1.7);
                    ctx.roundedRect(25.2, 8.2, 3.3, 18.5, 1.65, 1.65);
                    ctx.fill();
                    // Palm rounded lower cup
                    ctx.beginPath();
                    ctx.roundedRect(11.5, 20.0, 17.0, 15.0, 6.5, 6.5);
                    ctx.fill();
                    // Angled thumb on right
                    ctx.save();
                    ctx.translate(31.8, 22.5);
                    ctx.rotate(0.45);
                    ctx.beginPath();
                    ctx.roundedRect(-2.0, -5.5, 3.8, 13.5, 1.9, 1.9);
                    ctx.fill();
                    ctx.restore();
                    // Lower palm curve smoothing
                    ctx.beginPath();
                    ctx.arc(20.5, 29.5, 9.0, 0, Math.PI, false);
                    ctx.fill();
                }
            }
        }

        Text {
            x: 79
            y: 15
            text: "You can manage camera, microphone, screen sharing, and location\naccess for this web app in Privacy & Security Settings."
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            color: root.primaryText
        }

        Rectangle {
            x: 296.5
            y: 55
            width: 188.5
            height: 24
            radius: 6
            color: privMa.pressed ? root.cardBtnPress : root.cardBtnFill

            Text {
                anchors.centerIn: parent
                text: "Privacy & Security Settings"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.btnText
            }

            MouseArea {
                id: privMa
                anchors.fill: parent
                onClicked: root.privacySettingsRequested()
            }
        }
    }

    Text {
        x: 264.5
        y: 138
        width: 88.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Website Data:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 357
        y: 134
        width: 150.5
        height: 24
        radius: 6
        color: clearMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Clear Website Data…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: clearMa
            anchors.fill: parent
            onClicked: root.clearWebsiteDataRequested()
        }
    }

    Text {
        x: 268.5
        y: 171
        width: 84.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Notifications:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 357
        y: 167
        width: 148
        height: 24
        radius: 6
        color: notifMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Notification Settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: notifMa
            anchors.fill: parent
            onClicked: root.notificationSettingsRequested()
        }
    }

    Rectangle {
        x: 730
        y: 161
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
