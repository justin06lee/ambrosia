// RemoteManagementSettingsSheet.qml — macOS 26 Remote Management Computer Settings sheet
// Nib: SharingPrefsExtension.appex/ARDBundle-win-527x265 (527x275)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 527
    implicitHeight: 275
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool showStatusInMenuBar: false
    property bool anyoneMayRequestControl: false
    property bool vncWithPassword: false
    property alias vncPassword: vncInput.text
    property alias info1: info1Input.text
    property alias info2: info2Input.text
    property alias info3: info3Input.text
    property alias info4: info4Input.text

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbChkInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    component ArdCheck: Item {
        id: ac
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: ac.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: acCv
                anchors.fill: parent
                visible: ac.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.cbChkInk
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { acCv.requestPaint() } }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: ac.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: ac.toggled() }
    }

    ArdCheck {
        x: 20; y: 20; width: 350
        label: "Always show Remote Management status in menu bar"
        checked: root.showStatusInMenuBar
        onToggled: root.showStatusInMenuBar = !root.showStatusInMenuBar
    }
    ArdCheck {
        x: 20; y: 48; width: 330
        label: "Anyone may request permission to control screen"
        checked: root.anyoneMayRequestControl
        onToggled: root.anyoneMayRequestControl = !root.anyoneMayRequestControl
    }
    ArdCheck {
        x: 20; y: 77; width: 315
        label: "VNC viewers may control screen with password:"
        checked: root.vncWithPassword
        onToggled: root.vncWithPassword = !root.vncWithPassword
    }
    Rectangle {
        x: 339.5; y: 72; width: 168.5; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput {
            id: vncInput
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true
        }
    }

    Text {
        x: 19; y: 116; width: 160; height: 16
        text: "Computer Information"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 19; y: 136; width: 320; height: 14
        text: "These fields are displayed in the System Overview Report."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Info 1..4 fields
    Text { x: 19; y: 161; width: 41; height: 16; text: "Info 1:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 62; y: 156; width: 181; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput { id: info1Input; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true }
    }
    Text { x: 19; y: 192; width: 42; height: 16; text: "Info 2:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 62; y: 187; width: 181; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput { id: info2Input; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true }
    }
    Text { x: 284; y: 161; width: 42; height: 16; text: "Info 3:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 327.5; y: 156; width: 180.5; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput { id: info3Input; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true }
    }
    Text { x: 284; y: 192; width: 43; height: 16; text: "Info 4:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 327.5; y: 187; width: 180.5; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput { id: info4Input; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true }
    }

    Rectangle {
        x: 351; y: 232; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 435; y: 232; width: 72; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
