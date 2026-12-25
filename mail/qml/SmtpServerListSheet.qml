import QtQuick
import Ambrosia

// Mail Edit SMTP Server List sheet, pixel-matched to macOS 27.3 Mail's
// SMTPSettings.nib (471×507 pt).
Rectangle {
    id: root

    implicitWidth: 471
    implicitHeight: 507
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property bool showTabPill: true
    property var servers: []
    property int activeTab: 0
    property string descriptionText: ""
    property string userNameText: ""
    property string passwordText: ""
    property string hostNameText: ""
    property bool autoManage: true
    property string portText: ""
    property bool useTls: false
    property string authMethod: "<Noloc>"

    signal addServerClicked()
    signal removeServerClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color phInk: dark ? "#9a9a9a" : "#787878"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#323232" : "#e8e8e8"
    readonly property color colDivider: dark ? "#444444" : "#e5e5e5"
    readonly property color headerInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color boxBorderOuter: dark ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dark ? "#363434" : "#f4f4f4"
    readonly property color innerDiv: dark ? "#454343" : "#dedede"
    readonly property color fieldFill: dark ? "#212121" : "#f9f9f9"
    readonly property color fieldBorder: dark ? "#464646" : "#dbdbdb"
    readonly property color checkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color checkOffFill: dark ? "#3d3b3b" : "#eeeeee"
    readonly property color boxPopFill: dark ? "#424141" : "#e9e9e9"
    readonly property color disPopFill: dark ? "#373737" : "#f1f1f1"
    readonly property bool hasSelection: !matchNib && servers.length > 0

    component SmtpField: Rectangle {
        property string value: ""
        property string placeholder: ""
        property bool rightAlign: false
        height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 6.5; y: 0; width: parent.width - 13; height: parent.height
            text: parent.value.length > 0 ? parent.value : parent.placeholder
            color: parent.value.length > 0 ? root.labelInk : root.phInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: parent.rightAlign ? Text.AlignRight : Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
        }
    }

    // SMTP Servers Table (x=20, y=16, w=431, h=142)
    Rectangle {
        x: 20; y: 16; width: 431; height: 142
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 429; height: 27
            Text { x: 10.5; y: 6.5; width: 96; height: 15; text: "Description"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 109.5; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { x: 115.5; y: 6.5; width: 96; height: 15; text: "Server Name"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 215; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { x: 221; y: 6.5; width: 178; height: 15; text: "In Use By Account"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 404.5; y: 6; width: 1; height: 16; color: root.colDivider }
        }
        Rectangle { x: 1; y: 28; width: 429; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 429; height: 0.5; color: root.headerShadow }
    }

    // Segmented + | - control (x=20, y=166, w=48, h=24, r=7)
    Rectangle {
        x: 20; y: 166; width: 48; height: 24; radius: 7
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

    // Tabbed details box (x=20, y=207, w=431, h=244, r=5, double 0.5pt rim)
    Rectangle {
        x: 20; y: 207; width: 431; height: 244; radius: 5
        color: root.boxBorderOuter
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 4.5
            color: root.boxBorderInner
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 4
                color: root.boxFill
            }
        }
    }

    // Tab pill strip centered at top of box (x=144.5, y=197.5, w=182, h=20, r=5)
    Rectangle {
        visible: root.showTabPill
        x: 144.5; y: 197.5; width: 182; height: 20; radius: 5
        color: root.matchNib ? root.color : root.btnFill
        Rectangle {
            visible: !root.matchNib
            x: root.activeTab === 0 ? 1 : 109; y: 1; width: root.activeTab === 0 ? 108 : 72; height: 18; radius: 4
            color: root.dark ? "#545454" : "#ffffff"
        }
        Text { visible: !root.matchNib; x: 1; y: 0; width: 108; height: 20; text: "Account Information"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        Text { visible: !root.matchNib; x: 109; y: 0; width: 72; height: 20; text: "Advanced"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
    }

    // Form rows inside box
    Text { x: 75; y: 233; width: 106.5; height: 16; text: "Description:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 229; width: 242.5; value: root.descriptionText; placeholder: root.hasSelection ? "" : "No Selection" }

    Rectangle { x: 40; y: 259.5; width: 391; height: 1; color: root.innerDiv }

    Text { x: 75; y: 272; width: 106.5; height: 16; text: "User Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 268; width: 242.5; value: root.userNameText; placeholder: root.hasSelection ? "" : "No Selection" }

    Text { x: 75; y: 302; width: 106.5; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 298; width: 242.5; value: root.passwordText; placeholder: root.hasSelection ? "" : "No Selection" }

    Text { x: 75; y: 332; width: 106.5; height: 16; text: "Host Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 328; width: 242.5; value: root.hostNameText; placeholder: root.hasSelection ? "" : "No Selection" }

    // Automatically manage connection settings
    Item {
        x: 190; y: 359; width: 240; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: (root.hasSelection && root.autoManage) ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.hasSelection && root.autoManage
                anchors.fill: parent
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d")
                    if (!c) return
                    c.clearRect(0, 0, width, height)
                    c.strokeStyle = tick; c.lineWidth = 1.65; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(3.5, 7.2); c.lineTo(6.0, 9.8); c.lineTo(10.6, 4.2); c.stroke()
                }
            }
        }
        Text { x: 17.5; y: 0; height: 14; text: "Automatically manage connection settings"; color: root.hasSelection ? root.headerInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; enabled: root.hasSelection; onClicked: root.autoManage = !root.autoManage }
    }

    Text { x: 75; y: 384; width: 106.5; height: 16; text: "Port:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmtpField { x: 189; y: 380; width: 148; value: root.portText; placeholder: root.hasSelection ? "" : "0"; rightAlign: true }

    Item {
        x: 344; y: 385; width: 90; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: (root.hasSelection && root.useTls) ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.hasSelection && root.useTls
                anchors.fill: parent
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d")
                    if (!c) return
                    c.clearRect(0, 0, width, height)
                    c.strokeStyle = tick; c.lineWidth = 1.65; c.lineCap = "round"; c.lineJoin = "round"
                    c.beginPath(); c.moveTo(3.5, 7.2); c.lineTo(6.0, 9.8); c.lineTo(10.6, 4.2); c.stroke()
                }
            }
        }
        Text { x: 17.5; y: 0; height: 14; text: "Use TLS/SSL"; color: root.hasSelection ? root.headerInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; enabled: root.hasSelection; onClicked: root.useTls = !root.useTls }
    }

    Text { x: 75; y: 413; width: 106.5; height: 16; text: "Authentication:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 190; y: 411; width: 240.5; height: 20; radius: 5
        color: root.hasSelection ? root.boxPopFill : root.disPopFill
        Text {
            visible: root.hasSelection
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: root.authMethod
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: 3.5; width: 11; height: 13
            property color ink: root.hasSelection ? root.btnInk : root.disabledInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
        Text { anchors.centerIn: parent; text: "?"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 307; y: 463; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 385; y: 463; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
