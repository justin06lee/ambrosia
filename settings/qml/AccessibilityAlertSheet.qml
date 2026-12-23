import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Alert"
    property string subtitleText: "Subtitle"
    property string okText: "OK"
    property string cancelText: "Cancel"
    property bool dontAskAgain: false

    signal accepted()
    signal cancelled()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 260
    implicitHeight: 288

    Rectangle { anchors.fill: parent; color: root.groundColor }

    // Original Ambrosia sky-blue folder + alias badge vector art (98, 20, 64x64)
    Canvas {
        x: 98; y: 20; width: 64; height: 64
        property bool isDark: root.dark; onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = "#3ba9e6"
            ctx.beginPath(); ctx.roundedRect(2, 8, 24, 12, 4, 4); ctx.fill()
            ctx.beginPath(); ctx.roundedRect(2, 12, 60, 42, 5.5, 5.5); ctx.fill()
            var g = ctx.createLinearGradient(0, 17, 0, 55)
            g.addColorStop(0.0, "#64c6f7")
            g.addColorStop(1.0, "#3db2ef")
            ctx.fillStyle = g
            ctx.beginPath(); ctx.roundedRect(2, 17, 60, 38, 5.5, 5.5); ctx.fill()
            ctx.strokeStyle = "rgba(255,255,255,0.35)"; ctx.lineWidth = 1
            ctx.beginPath(); ctx.moveTo(6, 17.5); ctx.lineTo(58, 17.5); ctx.stroke()
            ctx.fillStyle = "#e6e7e9"
            ctx.beginPath(); ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2); ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.18)"; ctx.lineWidth = 0.8; ctx.stroke()
            ctx.strokeStyle = "#181818"; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(7.5, 57.0); ctx.quadraticCurveTo(8.0, 51.5, 13.5, 51.5)
            ctx.moveTo(10.8, 49.0); ctx.lineTo(13.8, 51.5); ctx.lineTo(11.0, 54.0)
            ctx.stroke()
        }
    }

    Text {
        x: 20; y: 109; width: 220; height: 16
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.primaryInk
    }

    Text {
        x: 20; y: 133; width: 220; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.subtitleText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.primaryInk
    }

    // Full-width macOS 27.3 alert pill buttons (20, 172 & 212, 220x28, radius 14)
    Rectangle {
        x: 20; y: 172; width: 220; height: 28; radius: 14
        color: okMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: root.okText; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
    Rectangle {
        x: 20; y: 212; width: 220; height: 28; radius: 14
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: root.cancelText; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    // Don't ask again checkbox (72, 252, 116x16)
    Item {
        x: 72; y: 252; width: 116; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.dontAskAgain ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: root.dontAskAgain
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: -0.5; height: 17; verticalAlignment: Text.AlignVCenter
            text: "Don't ask again"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.dontAskAgain = !root.dontAskAgain }
    }
}
