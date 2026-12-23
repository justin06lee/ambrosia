import QtQuick
import Ambrosia

// Mail Settings > Accounts > Exchange (EWS) Mailbox Behaviors pane,
// pixel-matched to macOS 27.3's EWSMailboxBehaviorsController (334×300 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool storeDrafts: true
    property bool storeSent: true
    property bool storeJunk: true
    property bool storeDeleted: true
    property var eraseChoices: ["", "Never", "After one day", "After one week", "After one month", "When quitting Mail"]
    property int eraseJunkIndex: 1
    property int eraseDeletedIndex: 4

    implicitWidth: 334
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#303030"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

    component SmallCheck: Item {
        id: sc
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 20; width: 294; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: sc.checked
                ? (root.activeControls ? (root.dark ? "#0d7eff" : "#0078fb") : (root.dark ? "#434141" : "#dbdbdb"))
                : (root.dark ? "#393838" : "#e6e6e6")
            Canvas {
                visible: sc.checked
                anchors.fill: parent
                property color ink: root.activeControls ? "#ffffff" : (root.dark ? "#e3e2e2" : "#212121")
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(3.5, 7.5); c.lineTo(6.0, 10.0); c.lineTo(10.8, 4.2); c.stroke();
                }
            }
        }
        Text { x: 19; y: 0; text: sc.label; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: sc.toggled() }
    }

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
            property color ink: root.dark ? "#d8d8d8" : "#262626"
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
        MouseArea { anchors.fill: parent; onClicked: sp.chosen((sp.currentIndex + 1) % Math.max(1, sp.items.length)) }
    }

    SmallCheck { y: 20; checked: root.storeDrafts; label: "Store draft messages on the server"; onToggled: root.storeDrafts = !root.storeDrafts }
    SmallCheck { y: 40; checked: root.storeSent; label: "Store sent messages on the server"; onToggled: root.storeSent = !root.storeSent }
    SmallCheck { y: 60; checked: root.storeJunk; label: "Store junk messages on the server"; onToggled: root.storeJunk = !root.storeJunk }

    Text { x: 37; y: 85; text: "Erase junk messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { x: 158.5; y: 82; width: 155.5; items: root.eraseChoices; currentIndex: root.eraseJunkIndex; onChosen: (i) => root.eraseJunkIndex = i }

    SmallCheck { y: 110; checked: root.storeDeleted; label: "Store deleted messages on the server"; onToggled: root.storeDeleted = !root.storeDeleted }

    Text { x: 37; y: 135; text: "Erase deleted messages:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { x: 176; y: 132; width: 138; items: root.eraseChoices; currentIndex: root.eraseDeletedIndex; onChosen: (i) => root.eraseDeletedIndex = i }
}
