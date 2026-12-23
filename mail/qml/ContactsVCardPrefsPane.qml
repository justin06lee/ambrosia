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
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color disPopupFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disPopupText: dark ? "#6f6e6e" : "#9a9a9a"

    // vCard Format radios
    Text {
        x: 119.5
        y: 19
        width: 90.5
        horizontalAlignment: Text.AlignRight
        text: "vCard Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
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
                x: 5
                y: 5
                width: 6
                height: 6
                radius: 3
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "3.0"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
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
                x: 5
                y: 5
                width: 6
                height: 6
                radius: 3
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0
            text: "2.1"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.vcard21 = true }
    }

    // vCard 2.1 Encoding popup (216, 59.5, 212x24)
    Text {
        x: 85.5
        y: 62
        width: 124.5
        horizontalAlignment: Text.AlignRight
        text: "vCard 2.1 Encoding:"
        font.family: Theme.uiFont
        font.pixelSize: 13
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
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.encodings[root.encodingIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.vcard21 ? root.btnText : root.disPopupText
        }

        Canvas {
            id: encChev
            x: 193
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.vcard21 ? root.btnText : root.disPopupText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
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
            width: 16; height: 16; radius: 4
            color: root.privateMeCard ? root.checkActiveFill : root.checkFill
            Text { visible: root.privateMeCard; anchors.centerIn: parent; text: "\u2713"; font.pixelSize: 11; font.weight: Font.Bold; color: root.checkGlyph }
        }
        Text { x: 22; y: 0; text: "Enable private me card"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.privateMeCard = !root.privateMeCard }
    }

    Item {
        x: 216
        y: 126
        width: 170
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.exportNotes ? root.checkActiveFill : root.checkFill
            Text { visible: root.exportNotes; anchors.centerIn: parent; text: "\u2713"; font.pixelSize: 11; font.weight: Font.Bold; color: root.checkGlyph }
        }
        Text { x: 22; y: 0; text: "Export notes in vCards"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.exportNotes = !root.exportNotes }
    }

    Item {
        x: 216
        y: 150
        width: 175
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.exportPhotos ? root.checkActiveFill : root.checkFill
            Text { visible: root.exportPhotos; anchors.centerIn: parent; text: "\u2713"; font.pixelSize: 11; font.weight: Font.Bold; color: root.checkGlyph }
        }
        Text { x: 22; y: 0; text: "Export photos in vCards"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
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
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
