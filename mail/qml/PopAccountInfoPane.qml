import QtQuick
import Ambrosia

// Mail Settings > Accounts > POP Account Information pane, pixel-matched to
// macOS 27.3's POPAccountInformationController (338×300 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool canToggleEnable: true
    property bool accountEnabled: true
    property string statusText: ""
    property string accountDescription: ""
    property var emailAddresses: ["Edit Email Addresses…"]
    property int currentEmail: 0
    property bool removeFromServer: true
    property var removeSchedules: ["", "Immediately", "After one day", "After one week", "After one month", "When moved from Inbox"]
    property int currentRemoveSchedule: 5
    property string skipOverKb: ""

    signal removeNowClicked()

    implicitWidth: 335.5
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color inkDisabled: dark ? "#666666" : "#c9c9c9"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"

    component SmallCheck: Item {
        id: sc
        property bool checked: false
        property bool enabledCtrl: true
        property string label: ""
        signal toggled()
        height: 14
        width: 298

        Rectangle {
            width: 14; height: 14; radius: 4
            color: !sc.enabledCtrl
                 ? (root.dark ? "#343232" : "#f5f5f5")
                 : (sc.checked
                    ? (root.activeControls ? "#017aff" : (root.dark ? "#4c4b4b" : "#e2e2e2"))
                    : (root.dark ? "#403f3f" : "#ebebeb"))
            Canvas {
                visible: sc.checked
                anchors.fill: parent
                property color tick: root.activeControls ? "#ffffff" : (root.dark ? "#e3e2e2" : "#212121")
                onTickChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = tick;
                    c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(3.5, 7.5); c.lineTo(6.0, 10.0); c.lineTo(10.8, 4.2); c.stroke();
                }
            }
        }
        Text {
            x: 18; y: 0.5
            text: sc.label
            color: sc.enabledCtrl ? root.checkInk : root.inkDisabled
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; enabled: sc.enabledCtrl; onClicked: sc.toggled() }
    }

    component SmallPopup: Rectangle {
        id: sp
        property var items: [""]
        property int currentIndex: 0
        property bool enabledCtrl: true
        signal chosen(int index)
        height: 20; radius: 5.5
        color: sp.enabledCtrl ? root.ctrlFill : (root.dark ? "#2f2f2f" : "#f7f7f7")

        Text {
            x: 8; width: parent.width - 24; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: sp.enabledCtrl ? root.ctrlInk : root.inkDisabled
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 16; y: 4; width: 10; height: 12
            property color ink: sp.enabledCtrl ? root.ctrlInk : root.inkDisabled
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
            anchors.fill: parent; enabled: sp.enabledCtrl
            onClicked: sp.chosen((sp.currentIndex + 1) % Math.max(1, sp.items.length))
        }
    }

    SmallCheck {
        x: 105.5; y: 20; width: 212.5
        enabledCtrl: root.canToggleEnable
        checked: root.accountEnabled
        label: "Enable this account"
        onToggled: root.accountEnabled = !root.accountEnabled
    }

    Text { x: 96.5 - implicitWidth; y: 43.5; text: "Status:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Text { x: 105.5; y: 43.5; text: root.statusText; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Text { x: 96.5 - implicitWidth; y: 70.5; text: "Description:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Rectangle {
        x: 104.5; y: 65; width: 212; height: 24; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountDescription; onTextEdited: root.accountDescription = text
            color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; selectByMouse: true
        }
    }

    Text { x: 96.5 - implicitWidth; y: 99.5; text: "Email Address:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup {
        x: 105.5; y: 96; width: 212.5
        items: root.emailAddresses; currentIndex: root.currentEmail
        onChosen: (i) => root.currentEmail = i
    }

    Rectangle { x: 12; y: 123.5; width: 311.5; height: 1; color: root.dark ? "#474646" : "#eaeaea" }

    SmallCheck {
        x: 20; y: 133; width: 298
        checked: root.removeFromServer
        label: "Remove copy from server after retrieving a message:"
        onToggled: root.removeFromServer = !root.removeFromServer
    }

    SmallPopup {
        x: 37; y: 155; width: 167
        enabledCtrl: root.removeFromServer
        items: root.removeSchedules; currentIndex: root.currentRemoveSchedule
        onChosen: (i) => root.currentRemoveSchedule = i
    }

    Rectangle {
        x: 212; y: 155; width: 86.5; height: 20; radius: 5.5
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Remove now"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: root.removeNowClicked() }
    }

    Text { x: 20; y: 187.5; text: "Prompt me to skip messages over"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    Rectangle {
        x: 204.5; y: 182; width: 89; height: 24; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#3f3e3e" : "#e0e0e0"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.skipOverKb; onTextEdited: root.skipOverKb = text
            color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; selectByMouse: true
        }
    }
    Text { x: 303; y: 187.5; text: "KB"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
}
