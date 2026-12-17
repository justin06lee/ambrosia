import QtQuick
import Ambrosia

// Mail Settings > Accounts > IMAP Mailbox Behaviors pane, pixel-matched to
// macOS 26's IMAPMailboxBehaviorsController (266×300 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var mailboxChoices: [""]
    property var eraseChoices: ["", "Never", "After one day", "After one week", "After one month", "When quitting Mail"]
    property int draftsIndex: 0
    property int sentIndex: 0
    property int junkIndex: 0
    property int eraseJunkIndex: 0
    property int trashIndex: 0
    property int eraseDeletedIndex: 0
    property int archiveIndex: 0

    width: 266
    height: 300
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    component SmallPopup: Rectangle {
        id: sp
        property var items: [""]
        property int currentIndex: 0
        signal chosen(int index)
        x: 108
        width: 138
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            x: 7; width: parent.width - 23; anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 15; y: 4; width: 10; height: 12
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#262626";
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5, 2); ctx.lineTo(7.5, 4.5);
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5, 10); ctx.lineTo(7.5, 7.5);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { parent.requestPaint(); } }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: sp.chosen((sp.currentIndex + 1) % Math.max(1, sp.items.length))
        }
    }

    Text { x: 100 - implicitWidth; y: 23; text: "Drafts Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 20; items: root.mailboxChoices; currentIndex: root.draftsIndex; onChosen: (i) => root.draftsIndex = i }

    Text { x: 100 - implicitWidth; y: 51; text: "Sent Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 48; items: root.mailboxChoices; currentIndex: root.sentIndex; onChosen: (i) => root.sentIndex = i }

    Text { x: 100 - implicitWidth; y: 79; text: "Junk Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 76; items: root.mailboxChoices; currentIndex: root.junkIndex; onChosen: (i) => root.junkIndex = i }

    Text { x: 108; y: 104; text: "Erase junk messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 126; items: root.eraseChoices; currentIndex: root.eraseJunkIndex; onChosen: (i) => root.eraseJunkIndex = i }

    Text { x: 100 - implicitWidth; y: 157; text: "Trash Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 154; items: root.mailboxChoices; currentIndex: root.trashIndex; onChosen: (i) => root.trashIndex = i }

    Text { x: 108; y: 182; text: "Erase deleted messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 204; items: root.eraseChoices; currentIndex: root.eraseDeletedIndex; onChosen: (i) => root.eraseDeletedIndex = i }

    Text { x: 100 - implicitWidth; y: 235; text: "Archive Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 232; items: root.mailboxChoices; currentIndex: root.archiveIndex; onChosen: (i) => root.archiveIndex = i }
}
