import QtQuick
import Ambrosia

// Mail Settings > Accounts > POP Mailbox Behaviors pane, pixel-matched to
// macOS 26's POPMailboxBehaviorsController (302×300 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var eraseChoices: ["", "Never", "After one day", "After one week", "After one month", "When quitting Mail"]
    property int eraseJunkIndex: 0
    property int eraseDeletedIndex: 0
    property bool moveDeletedToTrash: true

    width: 302
    height: 300
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    component SmallPopup: Rectangle {
        id: sp
        property var items: [""]
        property int currentIndex: 0
        signal chosen(int index)
        height: 20; radius: 5; color: root.ctrlFill
        Text {
            x: 7; width: parent.width - 23; anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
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
        MouseArea { anchors.fill: parent; onClicked: sp.chosen((sp.currentIndex + 1) % Math.max(1, sp.items.length)) }
    }

    Text { x: 20; y: 23; text: "Erase junk messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { x: 141.5; y: 20; width: 140.5; items: root.eraseChoices; currentIndex: root.eraseJunkIndex; onChosen: (i) => root.eraseJunkIndex = i }

    Text { x: 20; y: 51; text: "Erase deleted messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { x: 159; y: 48; width: 123; items: root.eraseChoices; currentIndex: root.eraseDeletedIndex; onChosen: (i) => root.eraseDeletedIndex = i }

    Item {
        x: 20; y: 76; width: 262; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.moveDeletedToTrash ? (root.dark ? "#3e3e3e" : "#d4d4d4") : (root.dark ? "#343434" : "#dedede")
            Canvas {
                visible: root.moveDeletedToTrash
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = root.dark ? "#e1e1e1" : "#1f1f1f";
                    c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(3.5, 7.5); c.lineTo(6.0, 10.0); c.lineTo(10.8, 4.2); c.stroke();
                }
                Connections { target: root; function onDarkChanged() { parent.requestPaint(); } }
            }
        }
        Text { x: 19; y: 0; text: "Move deleted messages to the Trash mailbox"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: root.moveDeletedToTrash = !root.moveDeletedToTrash }
    }
}
