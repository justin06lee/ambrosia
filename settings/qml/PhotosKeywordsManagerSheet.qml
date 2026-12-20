import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 501
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var keywords: []
    property int selectedIndex: -1
    signal addKeywordRequested()
    signal removeKeywordRequested(int index)
    signal renameKeywordRequested(int index)
    signal assignShortcutRequested(int index)
    signal doneRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#ffffff" : "#000000"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color stripeBg: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrRule: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrShadow: "#343434"
    readonly property color colDiv: dark ? "#414141" : "#e5e5e5"
    readonly property color segDiv: dark ? "#717070" : "#c1c1c1"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Table box (14, 20, 473x233)
    Rectangle {
        x: 14; y: 20; width: 473; height: 233
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Header row (y=1..28 inside box)
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: 27
            color: root.tableBg
            Text {
                x: 10; y: 7
                text: "Keyword"
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                renderType: Text.QtRendering
            }
            Rectangle {
                x: 401; y: 6.5; width: 1; height: 15
                color: root.colDiv
            }
            Text {
                x: 407; y: 7
                text: "Shortcut"
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                renderType: Text.QtRendering
            }
        }
        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrRule }
        Rectangle { x: 1; y: 29; width: parent.width - 2; height: 0.5; color: root.hdrShadow; visible: root.dark }

        // Zebra alternating rows (start y=29.5 inside box, 19pt rows; odd rows 1,3,5,7,9 at y=48,86,124,162,200)
        Repeater {
            model: 5
            delegate: Rectangle {
                x: 1
                y: 48 + index * 38
                width: 471
                height: 19
                color: root.stripeBg
            }
        }

        // Interactive keyword rows overlay
        ListView {
            x: 1; y: 29.5; width: 471; height: 202.5
            clip: true
            model: root.keywords
            delegate: Item {
                width: 471; height: 19
                Rectangle {
                    anchors.fill: parent
                    color: root.selectedIndex === index ? (root.dk ? "#2c5496" : "#0063e1") : "transparent"
                }
                Text {
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    color: root.selectedIndex === index ? "#ffffff" : root.ink
                    font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
                }
                Text {
                    x: 407; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.shortcut || ""
                    color: root.selectedIndex === index ? "#ffffff" : root.ink
                    font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    // [+ | -] segmented control (14, 265, 64x24, r=6)
    Rectangle {
        x: 14; y: 265; width: 64; height: 24; radius: 6; color: root.btnBg
        Canvas {
            id: pmC; anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = root.segDiv
                ctx.fillRect(32.0, 5, 1, 14)
                ctx.strokeStyle = root.ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(11, 12); ctx.lineTo(21, 12); ctx.moveTo(16, 7); ctx.lineTo(16, 17); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(43, 12); ctx.lineTo(53, 12); ctx.stroke()
            }
        }
        MouseArea { x: 0; y: 0; width: 32; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.addKeywordRequested() }
        MouseArea { x: 32; y: 0; width: 32; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.removeKeywordRequested(root.selectedIndex) }
    }

    // Rename button (84, 265, 73x24, r=6)
    Rectangle {
        x: 84; y: 265; width: 73; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Rename"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.renameKeywordRequested(root.selectedIndex) }
    }

    // Shortcut button (163, 265, 76.5x24, r=6)
    Rectangle {
        x: 163; y: 265; width: 76.5; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Shortcut"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.assignShortcutRequested(root.selectedIndex) }
    }

    // OK button (421, 265, 66x24, r=6)
    Rectangle {
        x: 421; y: 265; width: 66; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneRequested() }
    }

    onDarkChanged: pmC.requestPaint()
}
