import QtQuick
import Ambrosia

// Mail Edit SMTP Server List sheet, pixel-matched to macOS 26 Mail's
// SMTPSettings.nib (470.5×507 pt).
Rectangle {
    id: root

    implicitWidth: 470.5
    implicitHeight: 507
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var servers: []
    property int activeTab: 0
    property string descriptionText: ""
    property string userNameText: ""
    property string passwordText: ""
    property string hostNameText: ""
    property bool autoManage: false
    property string portText: "0"
    property bool useTls: false
    property string authMethod: ""

    signal addServerClicked()
    signal removeServerClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color disabledInk: Theme.dark ? "#686868" : "#a4a4a4"
    readonly property color phInk: Theme.dark ? "#9e9e9e" : "#767676"
    readonly property color tableFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#3e3e3e" : "#e2e2e2"
    readonly property color headerLine: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color headerShadow: Theme.dark ? "#343434" : "#eaeaea"
    readonly property color colDivider: Theme.dark ? "#414141" : "#e5e5e5"
    readonly property color headerInk: Theme.dark ? "#ffffff" : "#343434"
    readonly property color btnFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color segDiv: Theme.dark ? "#545454" : "#cfcfcf"
    readonly property color boxFill: Theme.dark ? "#282828" : "#f0f0f0"
    readonly property color boxBorder: Theme.dark ? "#424242" : "#e2e2e2"
    readonly property color innerDiv: Theme.dark ? "#494949" : "#d6d6d6"
    readonly property color fieldFill: Theme.dark ? "#212121" : "#f9f9f9"
    readonly property color fieldBorder: Theme.dark ? "#424242" : "#d3d3d3"
    readonly property color disCheckFill: Theme.dark ? "#373737" : "#e6e6e6"
    readonly property color disPopFill: Theme.dark ? "#343434" : "#e4e4e4"

    component SmtpField: Rectangle {
        property string value: ""
        property string placeholder: "No Selection"
        property bool rightAlign: false
        height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 8; y: 0; width: parent.width - 16; height: parent.height
            text: parent.value.length > 0 ? parent.value : parent.placeholder
            color: parent.value.length > 0 ? root.labelInk : root.phInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            horizontalAlignment: parent.rightAlign ? Text.AlignRight : Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
        }
    }

    // SMTP Servers Table (x=20, y=20, w=431, h=142)
    Rectangle {
        x: 20; y: 20; width: 431; height: 142
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 429; height: 27
            Text { x: 10; y: 6; width: 105; height: 15; text: "Description"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 117.5; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { x: 124; y: 6; width: 104; height: 15; text: "Server Name"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 231; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { x: 237; y: 6; width: 180; height: 15; text: "In Use By Account"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter }
        }
        Rectangle { x: 1; y: 28; width: 429; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 429; height: 0.5; color: root.headerShadow }
    }

    // Segmented + | - control (x=20, y=170, w=48, h=24, r=6)
    Rectangle {
        x: 20; y: 170; width: 48; height: 24; radius: 6
        color: root.btnFill
        Item {
            x: 0; y: 0; width: 24; height: 24
            Rectangle { anchors.centerIn: parent; width: 10; height: 1.25; radius: 0.6; color: root.btnInk }
            Rectangle { anchors.centerIn: parent; width: 1.25; height: 10; radius: 0.6; color: root.btnInk }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addServerClicked() }
        }
        Rectangle { x: 23.5; y: 5; width: 1; height: 14; color: root.segDiv }
        Item {
            x: 24; y: 0; width: 24; height: 24
            Rectangle { anchors.centerIn: parent; width: 10; height: 1.25; radius: 0.6; color: root.btnInk }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeServerClicked() }
        }
    }

    // Tabbed details box (x=20, y=211, w=431, h=240, r=6)
    Rectangle {
        x: 20; y: 211; width: 431; height: 240; radius: 6
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    // Tab pill strip centered at top of box (x=144.5, y=201.5, w=182, h=20, r=5)
    Rectangle {
        x: 144.5; y: 201.5; width: 182; height: 20; radius: 5
        color: root.btnFill
        Rectangle {
            x: root.activeTab === 0 ? 1 : 109; y: 1; width: root.activeTab === 0 ? 108 : 72; height: 18; radius: 4
            color: Theme.dark ? "#545454" : "#ffffff"
        }
        Text { x: 1; y: 0; width: 108; height: 20; text: "Account Information"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        Text { x: 109; y: 0; width: 72; height: 20; text: "Advanced"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
    }

    // Form rows inside box
    Text { x: 75; y: 237; width: 106; height: 16; text: "Description:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 233; width: 243; value: root.descriptionText }

    Rectangle { x: 40; y: 263.5; width: 391; height: 1; color: root.innerDiv }

    Text { x: 75; y: 276; width: 106; height: 16; text: "User Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 272; width: 243; value: root.userNameText }

    Text { x: 75; y: 306; width: 106; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 302; width: 243; value: root.passwordText }

    Text { x: 75; y: 336; width: 106; height: 16; text: "Host Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 332; width: 243; value: root.hostNameText }

    // Automatically manage connection settings
    Rectangle { x: 190; y: 363; width: 14; height: 14; radius: 4; color: root.disCheckFill }
    Text { x: 209; y: 363; height: 14; text: "Automatically manage connection settings"; color: root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Text { x: 75; y: 388; width: 106; height: 16; text: "Port:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 384; width: 148; value: root.portText; rightAlign: true }

    Rectangle { x: 344; y: 389; width: 14; height: 14; radius: 4; color: root.disCheckFill }
    Text { x: 363; y: 389; height: 14; text: "Use TLS/SSL"; color: root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Text { x: 75; y: 417; width: 106; height: 16; text: "Authentication:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 190; y: 415; width: 241; height: 20; radius: 5
        color: root.disPopFill
        Canvas {
            x: parent.width - 17; y: 3.5; width: 11; height: 13
            property color ink: root.disabledInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.8, 4.8); ctx.lineTo(5.5, 2.1); ctx.lineTo(8.2, 4.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(2.8, 8.2); ctx.lineTo(5.5, 10.9); ctx.lineTo(8.2, 8.2); ctx.stroke()
            }
        }
    }

    // Bottom buttons: Help ?, Cancel, OK (y=463)
    Rectangle {
        x: 20; y: 463; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 307; y: 463; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 385; y: 463; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
