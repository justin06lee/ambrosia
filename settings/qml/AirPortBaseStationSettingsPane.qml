import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: ""
    property string devicePassword: ""
    property string verifyPassword: ""
    property bool rememberInKeychain: true

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 520
    implicitHeight: 458

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component BaseFieldRow: Item {
        property string label: ""
        property alias text: inp.text
        property bool secret: false
        x: 0; width: 520; height: 24

        Text {
            x: 41; y: 4; width: 161; height: 17
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.primaryInk
        }
        Rectangle {
            x: 206; y: 0; width: 279; height: 24; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                id: inp
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: parent.parent.secret ? TextInput.Password : TextInput.Normal
                Accessible.passwordEdit: echoMode === TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.primaryInk; clip: true
            }
        }
    }

    BaseFieldRow { y: 22; label: "Device Name:"; text: root.deviceName }
    BaseFieldRow { y: 52; label: "Device Password:"; text: root.devicePassword; secret: true }
    BaseFieldRow { y: 82; label: "Verify Password:"; text: root.verifyPassword; secret: true }

    // Remember this password in my keychain (205, 111, 281x18)
    Item {
        x: 205; y: 111; width: 281; height: 18
        Rectangle {
            x: 1; y: 1; width: 16; height: 16; radius: 4.5
            color: root.rememberInKeychain ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent
                visible: root.rememberInKeychain
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 23; y: 0.5; height: 17; verticalAlignment: Text.AlignVCenter
            text: "Remember this password in my keychain"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.rememberInKeychain = !root.rememberInKeychain }
    }
}
