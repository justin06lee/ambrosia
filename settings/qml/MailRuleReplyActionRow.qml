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
    property var actions: ["Reply to Message", "Forward Message", "Redirect Message", "Delete Message"]
    property int actionIndex: 0
    signal actionSelected(int index)
    signal replyTextRequested()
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

    // Action popup (10, 4, 132.5x20, r=5)
    Rectangle {
        x: 10; y: 4; width: 132.5; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.actions[root.actionIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: replyChev
            x: 114; y: 2; width: 14; height: 16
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

    // Reply message text... button (150.5, 4, 290.5x20, r=5)
    Rectangle {
        x: 150.5; y: 4; width: 290.5; height: 20; radius: 5; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Reply message text..."
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.replyTextRequested()
        }
    }

    // Round minus (451, 6, 16x16)
    Rectangle {
        x: 451; y: 6; width: 16; height: 16; radius: 8; color: root.btnBg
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

    // Round plus (476, 4, 20x20)
    Rectangle {
        x: 476; y: 4; width: 20; height: 20; radius: 10; color: root.btnBg
        Canvas {
            id: plusC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(6.0, 10.0); ctx.lineTo(14.0, 10.0); ctx.moveTo(10.0, 6.0); ctx.lineTo(10.0, 14.0); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addRowRequested() }
    }

    onDarkChanged: {
        replyChev.requestPaint()
        minusC.requestPaint()
        plusC.requestPaint()
    }
}
