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
    property var actions: ["Forward Message", "Reply to Message", "Redirect Message", "Delete Message"]
    property int actionIndex: 0
    property string recipients: ""
    signal actionSelected(int index)
    signal messageTextRequested()
    signal removeRowRequested()
    signal addRowRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dfdfdf" : "#232323"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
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
            id: fwdChev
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

    Text {
        x: 151
        y: 7
        text: "to:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        font.letterSpacing: Theme.trackingFor(11)
    }

    TextInput {
        x: 170
        y: 5
        width: 188
        height: 18
        verticalAlignment: TextInput.AlignVCenter
        text: root.recipients
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        clip: true
        font.letterSpacing: Theme.trackingFor(11)
        onTextEdited: root.recipients = text
    }

    // Message... button (365, 4, 76x20, r=5)
    Rectangle {
        x: 365; y: 4; width: 76; height: 20; radius: 5; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Message..."
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.messageTextRequested()
        }
    }

    // Round minus (450.5, 6, 16x16)
    Rectangle {
        x: 450.5; y: 6; width: 16; height: 16; radius: 8; color: root.btnBg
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
        fwdChev.requestPaint()
        minusC.requestPaint()
        plusC.requestPaint()
    }
}
