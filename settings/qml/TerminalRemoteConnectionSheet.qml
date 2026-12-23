import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string username: ""
    property string protocolName: "SSH 2 Protocol"
    property string commandLine: ""

    signal addService()
    signal removeService()
    signal addServer()
    signal removeServer()
    signal connectRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledBg: dark ? "#2c2a2a" : "#f5f5f5"
    readonly property color disabledInk: dark ? "#605f5f" : "#b7b7b7"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnBg: dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color sqBorder: dark ? "#5b5959" : "#b4b4b4"
    readonly property color sqTop: dark ? "#454343" : "#fafafa"
    readonly property color sqBot: dark ? "#3f3d3d" : "#f5f5f5"
    readonly property color sqSeam: dark ? "#848383" : "#b4b4b4"

    implicitWidth: 422
    implicitHeight: 400

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text { x: 18; y: 20; width: 60; height: 16; verticalAlignment: Text.AlignVCenter; text: "Service"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
    Text { x: 209; y: 20; width: 60; height: 16; verticalAlignment: Text.AlignVCenter; text: "Server"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }

    // NSBrowser well (20, 44, 382x196)
    Rectangle { x: 20; y: 44; width: 382; height: 196; color: root.wellBg }

    // Dual SmallSquare +/- button pairs (20, 250, 43x20) & (211, 250, 43x20)
    component AddRemoveBar: Rectangle {
        signal addClicked()
        signal removeClicked()
        y: 250; width: 43; height: 20
        color: root.sqBorder
        Canvas {
            x: 1; y: 1; width: 41; height: 18
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                var g = ctx.createLinearGradient(0, 0, 0, height)
                g.addColorStop(0.0, root.dark ? "#464444" : "#fafafa")
                g.addColorStop(1.0, root.dark ? "#3e3c3c" : "#f5f5f5")
                ctx.fillStyle = g
                ctx.fillRect(0, 0, width, height)
                ctx.fillStyle = root.sqSeam
                ctx.fillRect(20, 0, 1, height)
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#252525"
                ctx.lineWidth = 1.4; ctx.lineCap = "square"
                ctx.beginPath()
                ctx.moveTo(6.5, 9.0); ctx.lineTo(13.5, 9.0)
                ctx.moveTo(10.0, 5.5); ctx.lineTo(10.0, 12.5)
                ctx.moveTo(27.5, 9.0); ctx.lineTo(34.5, 9.0)
                ctx.stroke()
            }
        }
        MouseArea { x: 0; y: 0; width: 21; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: parent.addClicked() }
        MouseArea { x: 22; y: 0; width: 21; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: parent.removeClicked() }
    }

    AddRemoveBar { x: 20; onAddClicked: root.addService(); onRemoveClicked: root.removeService() }
    AddRemoveBar { x: 211; onAddClicked: root.addServer(); onRemoveClicked: root.removeServer() }

    // Horizontal rule (20, 279.5, 382x1)
    Rectangle { x: 20; y: 279.5; width: 382; height: 1; color: root.ruleColor }

    // User: (18, 288) + field (59.5, 283, 111x26) + disabled SSH 2 Protocol popup (177.5, 284, 224.5x24)
    Text { x: 18; y: 288; width: 38; height: 16; verticalAlignment: Text.AlignVCenter; text: "User:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }
    Rectangle {
        x: 59.5; y: 283; width: 111; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.username; onTextEdited: root.username = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
    }
    Rectangle {
        x: 177.5; y: 284; width: 224.5; height: 24; radius: 6
        color: root.disabledBg
        Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.protocolName; font.family: Theme.uiFont; font.pixelSize: 13; color: root.disabledInk }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 7; anchors.verticalCenter: parent.verticalCenter
            width: 12; height: 14
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.disabledInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }
    }

    // Full-width NSComboBox (19, 313, 384x26)
    Rectangle {
        x: 19; y: 313; width: 384; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.left: parent.left; anchors.right: cmdDrop.left; anchors.top: parent.top; anchors.bottom: parent.bottom
            anchors.leftMargin: 7; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandLine; onTextEdited: root.commandLine = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
        Rectangle {
            id: cmdDrop
            x: parent.width - 26; y: 3.5; width: 22; height: 19; radius: 4.5
            color: root.comboBtnBg
            Canvas {
                anchors.fill: parent
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(7.5, 7.8); ctx.lineTo(11.0, 11.4); ctx.lineTo(14.5, 7.8)
                    ctx.stroke()
                }
            }
        }
    }

    // Connect button (326.5, 356, 75.5x24)
    Rectangle {
        x: 326.5; y: 356; width: 75.5; height: 24; radius: 6
        color: conMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Connect"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: conMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectRequested() }
    }
}
