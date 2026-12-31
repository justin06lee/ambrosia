import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreWLANKit.framework/CWSecurityMismatchDialog.nib (450x136).
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property bool hostedInSheet: false
    property string titleText: "<Title>"
    property string descriptionText: "<Description>"
    property string cancelText: qsTr("Cancel")
    property string joinText: "Join"
    property string networkName: ""
    signal cancelClicked()
    signal joinClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelClicked()
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: wifiCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: wifiCanvas
        anchors.left: parent.left; anchors.leftMargin: 24; y: 16; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 32, cy = 54
            ctx.strokeStyle = "#007aff"
            ctx.lineCap = "butt"
            ctx.lineWidth = 7.2
            ctx.beginPath(); ctx.arc(cx, cy, 38.5, -Math.PI * 0.76, -Math.PI * 0.24); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, 25.0, -Math.PI * 0.76, -Math.PI * 0.24); ctx.stroke()
            ctx.fillStyle = "#007aff"
            ctx.beginPath()
            ctx.moveTo(cx, cy + 2)
            ctx.arc(cx, cy + 2, 13.5, -Math.PI * 0.75, -Math.PI * 0.25)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 106; y: 20; width: 324; height: 17
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 106; y: 45; width: 324; height: 38
        text: root.descriptionText
        color: root.inkPrimary
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignTop
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 278; y: 92; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.cancelText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { objectName: "wifiMismatchCancelBtn"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 360; y: 92; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.joinText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { objectName: "wifiMismatchJoinBtn"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.joinClicked() }
    }
}
