import QtQuick
import Ambrosia

// Mail Settings > Accounts > IMAP/POP Server Settings pane, pixel-matched to
// macOS 27.3's IMAPPOPServerSettingsController (371×509 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property string incomingTitle: ""
    property string inUser: ""
    property string inPass: ""
    property string inHost: ""
    property bool inAutoManage: true
    property string inPort: ""
    property bool inTls: true
    property string outUser: ""
    property string outPass: ""
    property string outHost: ""
    property bool outAutoManage: true
    property string outPort: ""
    property bool outTls: true

    signal advancedClicked()
    signal saveClicked()

    implicitWidth: 368.5
    implicitHeight: 509
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#303030"
    readonly property color inkPlaceholder: dark ? "#868686" : "#9a9a9a"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component SmallField: Rectangle {
        id: sf
        property string value: ""
        property string placeholder: ""
        property bool secret: false
        signal edited(string v)
        height: 24; radius: 5
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder

        TextInput {
            id: ti
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: sf.secret ? TextInput.Password : TextInput.Normal
            Accessible.passwordEdit: echoMode === TextInput.Password
            text: sf.value
            onTextEdited: sf.edited(text)
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
            selectByMouse: true
        }
        Text {
            x: 6; anchors.verticalCenter: parent.verticalCenter
            visible: ti.text.length === 0 && sf.placeholder.length > 0
            text: sf.placeholder
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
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
                ? (root.activeControls ? (root.dark ? "#0d7eff" : "#0078fb") : (root.dark ? "#434141" : "#dbdbdb"))
                : (root.dark ? "#393838" : "#e6e6e6")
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
                Connections { target: root; function onDarkChanged() { parent.requestPaint(); } }
            }
        }
        Text { x: 19; y: 0; text: sc.label; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: sc.toggled() }
    }

    component SmallPopup: Rectangle {
        x: 108; width: 240.5; height: 20; radius: 5; color: root.ctrlFill
        Canvas {
            x: parent.width - 15; y: 4; width: 10; height: 12
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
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
    }

    // Incoming section
    Text { x: 20; y: 20; text: root.incomingTitle; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.NativeRendering }

    Text { x: 100 - implicitWidth; y: 46; text: "User Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 41; width: 242.5; value: root.inUser; onEdited: (v) => root.inUser = v }

    Text { x: 100 - implicitWidth; y: 76; text: "Password:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 71; width: 242.5; secret: true; value: root.inPass; onEdited: (v) => root.inPass = v }

    Text { x: 100 - implicitWidth; y: 106; text: "Host Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 101; width: 242.5; value: root.inHost; onEdited: (v) => root.inHost = v }

    SmallCheck { x: 108; y: 132; width: 243; checked: root.inAutoManage; label: "Automatically manage connection settings"; onToggled: root.inAutoManage = !root.inAutoManage }

    Text { x: 100 - implicitWidth; y: 158; text: "Port:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 153; width: 148.5; value: root.inPort; onEdited: (v) => root.inPort = v }
    SmallCheck { x: 262.5; y: 158; width: 86; checked: root.inTls; label: "Use TLS/SSL"; onToggled: root.inTls = !root.inTls }

    Text { x: 100 - implicitWidth; y: 187; text: "Authentication:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 184 }

    Rectangle {
        x: 108; y: 212; width: 30; height: 20; radius: 5; color: root.ctrlFill
        MouseArea { anchors.fill: parent; onClicked: root.advancedClicked() }
    }

    // Outgoing section
    Text { x: 20; y: 240; text: "Outgoing Mail Server (SMTP)"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.NativeRendering }

    Text { x: 100 - implicitWidth; y: 265; text: "Account:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 262 }

    Rectangle { x: 20; y: 289.5; width: 328.5; height: 1; color: root.dark ? "#3f3d3d" : "#e5e5e5" }

    Text { x: 100 - implicitWidth; y: 303; text: "User Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 298; width: 242.5; value: root.outUser; onEdited: (v) => root.outUser = v }

    Text { x: 100 - implicitWidth; y: 333; text: "Password:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 328; width: 242.5; secret: true; value: root.outPass; onEdited: (v) => root.outPass = v }

    Text { x: 100 - implicitWidth; y: 363; text: "Host Name:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 358; width: 242.5; value: root.outHost; onEdited: (v) => root.outHost = v }

    SmallCheck { x: 108; y: 389; width: 243; checked: root.outAutoManage; label: "Automatically manage connection settings"; onToggled: root.outAutoManage = !root.outAutoManage }

    Text { x: 100 - implicitWidth; y: 415; text: "Port:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallField { x: 107; y: 410; width: 148.5; value: root.outPort; onEdited: (v) => root.outPort = v }
    SmallCheck { x: 262.5; y: 415; width: 86; checked: root.outTls; label: "Use TLS/SSL"; onToggled: root.outTls = !root.outTls }

    Text { x: 100 - implicitWidth; y: 444; text: "Authentication:"; color: root.inkPrimary; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
    SmallPopup { y: 441 }

    Rectangle {
        x: 303; y: 469; width: 45.5; height: 20; radius: 5
        color: saveMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
            renderType: Text.NativeRendering
        }
        MouseArea { id: saveMa; anchors.fill: parent; onClicked: root.saveClicked() }
    }
}
