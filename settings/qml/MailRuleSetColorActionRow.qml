import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 506
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property var actions: ["Set Color", "Move Message", "Copy Message", "Mark as Read", "Mark as Flagged", "Delete Message"]
    property int actionIndex: 0
    property var targets: ["of background", "of text"]
    property int targetIndex: 0
    property var colors: ["Gray", "Red", "Orange", "Yellow", "Green", "Blue", "Purple", "Other..."]
    property int colorIndex: 0
    signal actionSelected(int index)
    signal targetSelected(int index)
    signal colorSelected(int index)
    signal removeRowRequested()
    signal addRowRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dfdfdf" : "#232323"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dark ? "#dfdfdf" : "#232323"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Set Color popup (10, 5, 88.5x20, r=5)
    Rectangle {
        x: 10; y: 3; width: 88.5; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.actions[root.actionIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: actChev; x: 70; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.actionIndex = (root.actionIndex + 1) % root.actions.length; root.actionSelected(root.actionIndex) }
        }
    }

    // of background popup (106.5, 5, 115.5x20, r=5)
    Rectangle {
        x: 106.5; y: 2; width: 115.5; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.targets[root.targetIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: tgtChev; x: 97; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.targetIndex = (root.targetIndex + 1) % root.targets.length; root.targetSelected(root.targetIndex) }
        }
    }

    // Gray popup (230, 5, 78.5x20, r=5)
    Rectangle {
        x: 230; y: 3; width: 78.5; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.colors[root.colorIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
        Canvas {
            id: colChev; x: 60; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.colorIndex = (root.colorIndex + 1) % root.colors.length; root.colorSelected(root.colorIndex) }
        }
    }

    // Round minus (451, 7, 16x16)
    Rectangle {
        x: 451; y: 5; width: 16; height: 16; radius: 8; color: root.btnBg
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

    // Round plus (479, 7, 16x16)
    Rectangle {
        x: 479; y: 5; width: 16; height: 16; radius: 8; color: root.btnBg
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
        tgtChev.requestPaint()
        colChev.requestPaint()
        minusC.requestPaint()
        plusC.requestPaint()
    }
}
