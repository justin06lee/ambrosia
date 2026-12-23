import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreWLANKit.framework/CWAssistantDialog.nib (450x163).
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 163
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "No Internet Connection"
    property string bodyText: "Your Wi-Fi network is having trouble reaching the internet."
    property string pageIndexText: "1"
    property string pageTotalText: "3"
    signal previousClicked()
    signal nextClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: wifiCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia azure Wi-Fi signal waves + caution badge (64x64).
    Canvas {
        id: wifiCanvas
        x: 24; y: 16; width: 64; height: 64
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

            // Caution badge at (35, 39) -> global (59, 55), 20x20
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(45, 42); ctx.lineTo(53.5, 57); ctx.lineTo(36.5, 57); ctx.closePath()
            ctx.strokeStyle = "#f2f2f2"; ctx.lineWidth = 2.6; ctx.stroke()
            ctx.fillStyle = "#f0b418"; ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.fillRect(44.1, 47.0, 1.8, 5.2)
            ctx.beginPath(); ctx.arc(45, 54.4, 1.0, 0, Math.PI * 2); ctx.fill()
        }
    }

    Text {
        x: 106; y: 20; width: 324; height: 17
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 106; y: 45; width: 324; height: 34
        text: root.bodyText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 12
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 15
    }

    Text {
        x: 20; y: 125; width: 12; height: 14
        text: root.pageIndexText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 30; y: 125; width: 15.5; height: 14
        text: "of"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 43.5; y: 125; width: 12; height: 14
        text: root.pageTotalText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 106; y: 119; width: 81; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Previous"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.previousClicked() }
    }

    Rectangle {
        x: 199; y: 119; width: 81; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Next"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.nextClicked() }
    }

    Rectangle {
        x: 349; y: 119; width: 81; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "OK"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
