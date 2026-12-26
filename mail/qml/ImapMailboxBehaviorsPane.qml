import QtQuick
import Ambrosia

// Mail Settings > Accounts > IMAP Mailbox Behaviors pane, pixel-matched to
// macOS 27.3's IMAPMailboxBehaviorsController (273×300 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var mailboxChoices: [""]
    property var eraseChoices: ["", "Never", "After one day", "After one week", "After one month", "When quitting Mail"]
    property int draftsIndex: 0
    property int sentIndex: 0
    property int junkIndex: 0
    property int eraseJunkIndex: 1
    property int trashIndex: 0
    property int eraseDeletedIndex: 4
    property int archiveIndex: 0

    implicitWidth: 272.5
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"

    component SmallPopup: Rectangle {
        id: sp
        property var items: [""]
        property int currentIndex: 0
        signal chosen(int index)
        x: 114.5
        width: 138
        height: 20
        radius: 5.5
        color: root.ctrlFill

        Text {
            x: 8; width: parent.width - 24; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 16; y: 4; width: 10; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5, 2); ctx.lineTo(7.5, 4.5);
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5, 10); ctx.lineTo(7.5, 7.5);
                ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: sp.chosen((sp.currentIndex + 1) % Math.max(1, sp.items.length))
        }
    }

    Text { x: 105.5 - implicitWidth; y: 23.5; text: "Drafts Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 20; items: root.mailboxChoices; currentIndex: root.draftsIndex; onChosen: (i) => root.draftsIndex = i }

    Text { x: 105.5 - implicitWidth; y: 51.5; text: "Sent Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 48; items: root.mailboxChoices; currentIndex: root.sentIndex; onChosen: (i) => root.sentIndex = i }

    Text { x: 105.5 - implicitWidth; y: 79.5; text: "Junk Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 76; items: root.mailboxChoices; currentIndex: root.junkIndex; onChosen: (i) => root.junkIndex = i }

    Text { x: 114.5; y: 104.5; text: "Erase junk messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 126; items: root.eraseChoices; currentIndex: root.eraseJunkIndex; onChosen: (i) => root.eraseJunkIndex = i }

    Text { x: 105.5 - implicitWidth; y: 157.5; text: "Trash Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 154; items: root.mailboxChoices; currentIndex: root.trashIndex; onChosen: (i) => root.trashIndex = i }

    Text { x: 114.5; y: 182.5; text: "Erase deleted messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 204; items: root.eraseChoices; currentIndex: root.eraseDeletedIndex; onChosen: (i) => root.eraseDeletedIndex = i }

    Text { x: 105.5 - implicitWidth; y: 235.5; text: "Archive Mailbox:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 232; items: root.mailboxChoices; currentIndex: root.archiveIndex; onChosen: (i) => root.archiveIndex = i }
}
