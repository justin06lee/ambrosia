import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 506
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property var actions: ["Run AppleScript", "Reply to Message", "Forward Message", "Delete Message"]
    property int actionIndex: 0
    property var scripts: ["No AppleScript File Selected", "Open in Scripts Folder..."]
    property int scriptIndex: 0
    signal actionSelected(int index)
    signal scriptSelected(int index)
    signal removeRowRequested()
    signal addRowRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dfdfdf" : "#232323"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Action popup (10, 4, 124.5x20, r=5)
    Rectangle {
        x: 10; y: 4; width: 124.5; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.actions[root.actionIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: actChev
            x: 106; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.actionIndex = (root.actionIndex + 1) % root.actions.length
                root.actionSelected(root.actionIndex)
            }
        }
    }

    // Script popup (142.5, 4, 190x20, r=5)
    Rectangle {
        x: 142.5; y: 4; width: 190; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.scripts[root.scriptIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: scrChev
            x: 171.5; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.scriptIndex = (root.scriptIndex + 1) % root.scripts.length
                root.scriptSelected(root.scriptIndex)
            }
        }
    }

    // Round minus (450, 6, 16x16)
    Rectangle {
        x: 450; y: 6; width: 16; height: 16; radius: 8; color: root.btnBg
        Canvas {
            id: minusC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(4.5, 8.0); ctx.lineTo(11.5, 8.0); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeRowRequested() }
    }

    // Round plus (478, 6, 16x16)
    Rectangle {
        x: 478; y: 6; width: 16; height: 16; radius: 8; color: root.btnBg
        Canvas {
            id: plusC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(4.5, 8.0); ctx.lineTo(11.5, 8.0); ctx.moveTo(8.0, 4.5); ctx.lineTo(8.0, 11.5); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addRowRequested() }
    }

    onDarkChanged: {
        actChev.requestPaint()
        scrChev.requestPaint()
        minusC.requestPaint()
        plusC.requestPaint()
    }
}
