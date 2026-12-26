import QtQuick
import Ambrosia

// Mail Settings > Accounts > IMAP/POP Server Settings pane, pixel-matched to
// macOS 27.3's IMAPPOPServerSettingsController (371×509 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool showSaveButton: false
    property string incomingTitle: "Incoming Mail Server ()"
    property string inUser: ""
    property string inPass: ""
    property string inHost: ""
    property bool inAutoManage: true
    property string inPort: ""
    property bool inTls: false
    property string outUser: ""
    property string outPass: ""
    property string outHost: ""
    property bool outAutoManage: true
    property string outPort: ""
    property bool outTls: false

    signal advancedClicked()
    signal saveClicked()

    implicitWidth: 371
    implicitHeight: 509
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color inkPlaceholder: dark ? "#9a9a9a" : "#787878"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    component SmallField: Rectangle {
        id: sf
        property string value: ""
        property string placeholder: ""
        property bool secret: false
        signal edited(string v)
        height: 24; radius: 6
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder

        TextInput {
            id: ti
            anchors.fill: parent; anchors.leftMargin: 6.5; anchors.rightMargin: 6.5
            verticalAlignment: TextInput.AlignVCenter
            echoMode: sf.secret ? TextInput.Password : TextInput.Normal
            Accessible.passwordEdit: echoMode === TextInput.Password
            text: sf.value
            onTextEdited: sf.edited(text)
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            selectByMouse: true
        }
        Text {
            x: 6.5; anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            visible: ti.text.length === 0 && sf.placeholder.length > 0
            text: sf.placeholder
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
    }

    component SmallCheck: Item {
        id: sc
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: sc.checked
                ? (root.activeControls ? (root.dark ? "#0d7eff" : "#0078fb") : (root.dark ? "#4c4b4b" : "#e2e2e2"))
                : (root.dark ? "#403f3f" : "#ebebeb")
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
                    c.lineWidth = 1.65; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(3.5, 7.2); c.lineTo(6.0, 9.8); c.lineTo(10.6, 4.2); c.stroke();
                }
            }
        }
        Text { x: 18; y: 0.5; text: sc.label; color: root.checkInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: sc.toggled() }
    }

    component SmallPopup: Rectangle {
        x: 108; width: 240.5; height: 20; radius: 5; color: root.ctrlFill
        Canvas {
            x: parent.width - 17; y: 4; width: 12; height: 12
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.5, 4.7); ctx.lineTo(6.0, 2.2); ctx.lineTo(8.5, 4.7);
                ctx.moveTo(3.5, 7.3); ctx.lineTo(6.0, 9.8); ctx.lineTo(8.5, 7.3);
                ctx.stroke();
            }
        }
    }

    // Incoming section
    Text { x: 20; y: 20.5; text: root.incomingTitle; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Text { x: 99 - implicitWidth; y: 46.5; text: "User Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 41; width: 242.5; value: root.inUser; onEdited: (v) => root.inUser = v }

    Text { x: 99 - implicitWidth; y: 76.5; text: "Password:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 71; width: 242.5; secret: true; value: root.inPass; onEdited: (v) => root.inPass = v }

    Text { x: 99 - implicitWidth; y: 106.5; text: "Host Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 101; width: 242.5; value: root.inHost; onEdited: (v) => root.inHost = v }

    SmallCheck { x: 108; y: 132; width: 243; checked: root.inAutoManage; label: "Automatically manage connection settings"; onToggled: root.inAutoManage = !root.inAutoManage }

    Text { x: 99 - implicitWidth; y: 158.5; text: "Port:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 153; width: 148.5; value: root.inPort; onEdited: (v) => root.inPort = v }
    SmallCheck { x: 262.5; y: 158; width: 86; checked: root.inTls; label: "Use TLS/SSL"; onToggled: root.inTls = !root.inTls }

    Text { x: 99 - implicitWidth; y: 187.5; text: "Authentication:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 184 }

    Rectangle {
        x: 108; y: 212; width: 30; height: 20; radius: 5; color: root.ctrlFill
        MouseArea { anchors.fill: parent; onClicked: root.advancedClicked() }
    }

    // Outgoing section
    Text { x: 20; y: 240.5; text: "Outgoing Mail Server (SMTP)"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

    Text { x: 99 - implicitWidth; y: 265.5; text: "Account:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 262 }

    Rectangle { x: 20; y: 289.5; width: 328.5; height: 1; color: root.dark ? "#474646" : "#eaeaea" }

    Text { x: 99 - implicitWidth; y: 303.5; text: "User Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 298; width: 242.5; value: root.outUser; placeholder: "optional"; onEdited: (v) => root.outUser = v }

    Text { x: 99 - implicitWidth; y: 333.5; text: "Password:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 328; width: 242.5; secret: true; value: root.outPass; placeholder: "optional"; onEdited: (v) => root.outPass = v }

    Text { x: 99 - implicitWidth; y: 363.5; text: "Host Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 358; width: 242.5; value: root.outHost; onEdited: (v) => root.outHost = v }

    SmallCheck { x: 108; y: 389; width: 243; checked: root.outAutoManage; label: "Automatically manage connection settings"; onToggled: root.outAutoManage = !root.outAutoManage }

    Text { x: 99 - implicitWidth; y: 415.5; text: "Port:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallField { x: 107; y: 410; width: 148.5; value: root.outPort; onEdited: (v) => root.outPort = v }
    SmallCheck { x: 262.5; y: 415; width: 86; checked: root.outTls; label: "Use TLS/SSL"; onToggled: root.outTls = !root.outTls }

    Text { x: 99 - implicitWidth; y: 444.5; text: "Authentication:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
    SmallPopup { y: 441 }

    Rectangle {
        visible: root.showSaveButton
        x: 303; y: 469; width: 45.5; height: 20; radius: 5
        color: saveMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Save"
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { id: saveMa; anchors.fill: parent; onClicked: root.saveClicked() }
    }
}
