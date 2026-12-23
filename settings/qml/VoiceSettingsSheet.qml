import QtQuick
import Ambrosia

// Speech / Accessibility Voice Settings sheet (VoiceSettingsSheet, 382x246).
// Pixel-matched against macOS 27.3 Golden Gate SpeechObjects.framework (VoiceSettingsSheet.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 382
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var voices: ["Use System Voice"]
    property int voiceIndex: 0
    property bool customRate: false
    property real rate: 0.5
    property bool customVolume: false
    property real volume: 1.0

    signal playClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color trackFill: dark ? "#393838" : "#e6e6e6"
    readonly property color trackActive: dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: dark ? "#5a5959" : "#bdbdbd"

    Text {
        x: 41; y: 24; width: 42.5
        horizontalAlignment: Text.AlignRight
        text: "Voice:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 90.5; y: 20; width: 201; height: 24; radius: 6; color: root.btnFill
        Text {
            x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter
            text: root.voices[root.voiceIndex] || "Use System Voice"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText
            elide: Text.ElideRight
        }
        Canvas {
            id: voiceChev
            x: parent.width - 19; y: 5; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.btnText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(4, 5.5); ctx.lineTo(7, 2.5); ctx.lineTo(10, 5.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(4, 8.5); ctx.lineTo(7, 11.5); ctx.lineTo(10, 8.5); ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.voiceIndex = (root.voiceIndex + 1) % Math.max(1, root.voices.length)
        }
    }

    // Use custom rate checkbox
    Item {
        x: 45; y: 63; width: 130; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.customRate ? root.chkOnFill : root.chkFill
            Canvas {
                id: rateChk
                anchors.fill: parent; visible: root.customRate
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Use custom rate"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: root.customRate = !root.customRate }
    }

    // Rate slider (90.5, 87, 201x16, 5 ticks)
    Item {
        id: rateSlider
        x: 90.5; y: 87; width: 201; height: 18

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.trackFill
            Rectangle {
                x: 0; y: 0; height: 6; radius: 3
                width: Math.max(6, Math.min(parent.width, 10 + root.rate * (parent.width - 20)))
                color: root.trackActive
            }
        }

        Repeater {
            model: 5
            Rectangle {
                x: 9 + index * 45.5 - 0.75; y: 14.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.tickColor
            }
        }

        Rectangle {
            x: root.rate * (parent.width - 20); y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.rate = Math.max(0, Math.min(1, (m.x - 10) / (parent.width - 20))) }
            onPositionChanged: function(m) {
                if (pressed) root.rate = Math.max(0, Math.min(1, (m.x - 10) / (parent.width - 20)))
            }
        }
    }

    Text { x: 88.5; y: 112; width: 31; horizontalAlignment: Text.AlignHCenter; text: "Slow"; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold; color: root.labelText }
    Text { x: 169.5; y: 112; width: 43; horizontalAlignment: Text.AlignHCenter; text: "Normal"; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold; color: root.labelText }
    Text { x: 265; y: 112; width: 28.5; horizontalAlignment: Text.AlignHCenter; text: "Fast"; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold; color: root.labelText }

    // Use custom volume checkbox
    Item {
        x: 45; y: 142; width: 150; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.customVolume ? root.chkOnFill : root.chkFill
            Canvas {
                id: volChk
                anchors.fill: parent; visible: root.customVolume
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Use custom volume"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: root.customVolume = !root.customVolume }
    }

    // Volume slider (90.5, 167, 201x16, 10 ticks)
    Item {
        id: volSlider
        x: 90.5; y: 167; width: 201; height: 18

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.trackFill
            Rectangle {
                x: 0; y: 0; height: 6; radius: 3
                width: Math.max(6, Math.min(parent.width, 10 + root.volume * (parent.width - 20)))
                color: root.trackActive
            }
        }

        Repeater {
            model: 10
            Rectangle {
                x: 9 + index * 20.17 - 0.75; y: 14.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.tickColor
            }
        }

        Rectangle {
            x: root.volume * (parent.width - 20); y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.volume = Math.max(0, Math.min(1, (m.x - 10) / (parent.width - 20))) }
            onPositionChanged: function(m) {
                if (pressed) root.volume = Math.max(0, Math.min(1, (m.x - 10) / (parent.width - 20)))
            }
        }
    }

    Rectangle {
        x: 20; y: 203; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Play"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.playClicked() }
    }

    Rectangle {
        x: 206; y: 203; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 290; y: 203; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
