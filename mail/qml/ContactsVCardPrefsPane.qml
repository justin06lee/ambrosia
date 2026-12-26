import QtQuick
import Ambrosia

// Contacts.app vCard Preferences pane (ABVCardPreferencesModule, 540x181).
// Pixel-matched against macOS 27.3 Contacts.app (ABVCardPreferencesModule.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 540
    implicitHeight: 181
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool vcard21: false
    property int encodingIndex: 0
    property bool privateMeCard: true
    property bool exportNotes: true
    property bool exportPhotos: true

    readonly property var encodings: ["Unicode (UTF-8)", "Western (Mac OS Roman)", "Western (ISO Latin 1)"]

    signal helpClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color chkText: dark ? "#e3e3e3" : "#343434"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color disPopupFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disPopupText: dark ? "#6d6d6d" : "#c3c3c3"

    // vCard Format radios
    Text {
        x: 119.5
        y: 19.5
        width: 88
        horizontalAlignment: Text.AlignRight
        text: "vCard Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Item {
        x: 216
        y: 19
        width: 50
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: !root.vcard21 ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: !root.vcard21
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "3.0"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.vcard21 = false }
    }

    Item {
        x: 216
        y: 37
        width: 50
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.vcard21 ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: root.vcard21
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "2.1"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.vcard21 = true }
    }

    // vCard 2.1 Encoding popup (216, 59.5, 212x24)
    Text {
        x: 85.5
        y: 62.5
        width: 122
        horizontalAlignment: Text.AlignRight
        text: "vCard 2.1 Encoding:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 216
        y: 59.5
        width: 212
        height: 24
        radius: 7
        color: root.vcard21 ? root.btnFill : root.disPopupFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.encodings[root.encodingIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.vcard21 ? root.btnText : root.disPopupText
        }

        Canvas {
            id: encChev
            x: 192.5
            y: 4.5
            width: 12
            height: 15
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.vcard21 ? root.btnText : root.disPopupText;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { encChev.requestPaint(); }
                function onVcard21Changed() { encChev.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.vcard21
            onClicked: root.encodingIndex = (root.encodingIndex + 1) % root.encodings.length
        }
    }

    // Checkboxes (216, 102 / 126 / 150)
    Item {
        x: 216
        y: 102
        width: 170
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.privateMeCard ? root.checkActiveFill : root.checkFill
            Text { visible: root.privateMeCard; anchors.centerIn: parent; text: "\u2713"; font.pixelSize: 11; font.weight: Font.Bold; color: root.checkGlyph }
        }
        Text {
            x: 22; y: 0.5; text: "Enable private me card"
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.privateMeCard = !root.privateMeCard }
    }

    Item {
        x: 216
        y: 126
        width: 170
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.exportNotes ? root.checkActiveFill : root.checkFill
            Text { visible: root.exportNotes; anchors.centerIn: parent; text: "\u2713"; font.pixelSize: 11; font.weight: Font.Bold; color: root.checkGlyph }
        }
        Text {
            x: 22; y: 0.5; text: "Export notes in vCards"
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.exportNotes = !root.exportNotes }
    }

    Item {
        x: 216
        y: 150
        width: 175
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.exportPhotos ? root.checkActiveFill : root.checkFill
            Text { visible: root.exportPhotos; anchors.centerIn: parent; text: "\u2713"; font.pixelSize: 11; font.weight: Font.Bold; color: root.checkGlyph }
        }
        Text {
            x: 22; y: 0.5; text: "Export photos in vCards"
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.exportPhotos = !root.exportPhotos }
    }

    // Help (?) circular button (505, 142, 24x24)
    Rectangle {
        x: 505
        y: 142
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 15 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
