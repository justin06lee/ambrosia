import QtQuick
import Ambrosia

// Print Dialog Fax Modem Options PDE (FaxModemPDE, 307x120).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (FaxModemPDE.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 307
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool toneDialing: true
    property bool soundOn: true
    property bool waitForDialTone: true

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color offFill: dark ? "#393838" : "#e6e6e6"
    readonly property color onFill: dark ? "#434141" : "#dbdbdb"
    readonly property color onGlyph: dark ? "#e3e2e2" : "#212121"

    component RadioBtn: Item {
        id: rb
        property bool checked: false
        property string label: ""
        signal clicked()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: rb.checked ? root.onFill : root.offFill
            Rectangle {
                visible: rb.checked
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.onGlyph
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: rb.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: rb.clicked() }
    }

    Text {
        x: 18; y: 20; width: 49.5; horizontalAlignment: Text.AlignRight
        text: "Dialing:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    RadioBtn { x: 73.5; y: 20; width: 55; checked: root.toneDialing; label: "Tone"; onClicked: root.toneDialing = true }
    RadioBtn { x: 132.5; y: 20; width: 60; checked: !root.toneDialing; label: "Pulse"; onClicked: root.toneDialing = false }

    Text {
        x: 20.5; y: 44; width: 47; horizontalAlignment: Text.AlignRight
        text: "Sound:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }
    RadioBtn { x: 73.5; y: 44; width: 42; checked: root.soundOn; label: "On"; onClicked: root.soundOn = true }
    RadioBtn { x: 119; y: 44; width: 46; checked: !root.soundOn; label: "Off"; onClicked: root.soundOn = false }

    Item {
        x: 73.5; y: 76; width: 220; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.waitForDialTone ? root.onFill : root.offFill

            Canvas {
                id: tick
                visible: root.waitForDialTone
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset();
                    ctx.strokeStyle = root.onGlyph; ctx.lineWidth = 1.8;
                    ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.4); ctx.lineTo(6.7, 11.2); ctx.lineTo(11.8, 4.7);
                    ctx.stroke();
                }
                Connections { target: root; function onDarkChanged() { tick.requestPaint(); } }
                Connections { target: root; function onWaitForDialToneChanged() { tick.requestPaint(); } }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Wait for dial tone before dialing"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
        }
        MouseArea { anchors.fill: parent; onClicked: root.waitForDialTone = !root.waitForDialTone }
    }
}
