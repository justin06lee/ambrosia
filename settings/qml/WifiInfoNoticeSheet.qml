import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreWLANKit.framework/CWInfoDialog.nib (450x136).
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
    signal okClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.okClicked()
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 106; y: 45; width: 324; height: root.matchNib ? 14 : 40
        text: root.descriptionText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: root.matchNib ? Text.NoWrap : Text.WordWrap
        renderType: Text.NativeRendering
        verticalAlignment: root.matchNib ? Text.AlignVCenter : Text.AlignTop
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 360; y: 92; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: qsTr("OK"); color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { objectName: "wifiInfoOkBtn"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
