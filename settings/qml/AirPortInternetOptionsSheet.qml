import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string pppoeConnection: ""
    property string pppoeDisconnect: ""
    property string configureIpv6: ""
    property string ipv6Mode: ""
    property bool enableIpv6Sharing: true
    property string ipv6WanAddress: ""
    property string ipv6DefaultRoute: ""
    property string remoteIpv4Address: ""
    property string ipv6DelegatedPrefix: ""
    property string ipv6LanAddress: ""
    property bool useDynamicHostname: false
    property string hostname: ""
    property string username: ""
    property string password: ""

    signal cancelled()
    signal saved()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"

    width: 520
    height: 515
    implicitWidth: 520
    implicitHeight: 515

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text { x: 19; y: 11; text: "Internet Options"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; color: root.primaryInk }
    Rectangle { x: 22; y: 35.5; width: 480; height: 1; color: root.ruleColor }

    component PopRow: Item {
        property string label: ""
        property string value: ""
        x: 0; width: 520; height: 26
        Text { x: 60; y: 4; width: 159; height: 17; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
        Rectangle {
            x: 222; y: 1; width: 281; height: 24; radius: 6
            color: pMa.pressed ? root.ctrlPressed : root.ctrlBg
            Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: parent.parent.value; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
            Canvas {
                x: parent.width - 19; y: 4; width: 14; height: 16
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.2); ctx.lineTo(10.0, 6.2)
                    ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.8); ctx.lineTo(10.0, 9.8)
                    ctx.stroke()
                }
            }
            MouseArea { id: pMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
        }
    }

    component FieldRow: Item {
        property string label: ""
        property real labelX: 59
        property real labelW: 159
        property alias text: inp.text
        property bool secret: false
        x: 0; width: 520; height: 26
        Text { x: parent.labelX; y: 4; width: parent.labelW; height: 17; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
        Rectangle {
            x: 224; y: 0; width: 277; height: 24; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
            TextInput {
                id: inp
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: parent.parent.secret ? TextInput.Password : TextInput.Normal
                Accessible.passwordEdit: echoMode === TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
            }
        }
    }

    PopRow { y: 52; label: "PPPoE Connection:"; value: root.pppoeConnection }
    PopRow { y: 82; label: "PPPoE Disconnect if Idle:"; value: root.pppoeDisconnect }
    PopRow { y: 118; label: "Configure IPv6:"; value: root.configureIpv6 }
    PopRow { y: 145; label: "IPv6 Mode:"; value: root.ipv6Mode }

    // Enable IPv6 Connection Sharing (225, 178)
    Item {
        x: 225; y: 178; width: 251; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.enableIpv6Sharing ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: root.enableIpv6Sharing
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; text: "Enable IPv6 Connection Sharing"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.enableIpv6Sharing = !root.enableIpv6Sharing }
    }

    FieldRow { y: 203; label: "IPv6 WAN Address:"; text: root.ipv6WanAddress }
    FieldRow { y: 231; label: "IPv6 Default Route:"; text: root.ipv6DefaultRoute }
    FieldRow { y: 259; label: "Remote IPv4 Address:"; text: root.remoteIpv4Address }
    FieldRow { y: 287; label: "IPv6 Delegated Prefix:"; text: root.ipv6DelegatedPrefix }
    FieldRow { y: 315; label: "IPv6 LAN Address:"; text: root.ipv6LanAddress }

    // Use dynamic global hostname (223, 360)
    Item {
        x: 223; y: 360; width: 279; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: root.useDynamicHostname ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: root.useDynamicHostname
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; text: "Use dynamic global hostname"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useDynamicHostname = !root.useDynamicHostname }
    }

    FieldRow { y: 385; labelX: 85; labelW: 133; label: "Hostname:"; text: root.hostname }
    FieldRow { y: 412; labelX: 85; labelW: 133; label: "User:"; text: root.username }
    FieldRow { y: 439; labelX: 85; labelW: 133; label: "Password:"; text: root.password; secret: true }

    // Cancel (342, 475, 82x24) & Save (424, 475, 82x24)
    Rectangle {
        x: 342; y: 475; width: 82; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 424; y: 475; width: 82; height: 24; radius: 6
        color: savMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Save"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: savMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saved() }
    }
}
