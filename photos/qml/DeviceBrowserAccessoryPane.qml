import QtQuick
import Ambrosia

// Camera / Scanner Device Browser import accessory pane, pixel-matched to macOS 27.3
// ImageKit.framework IKDeviceBrowserAccessory.nib (240×146 pt).
Rectangle {
    id: root

    implicitWidth: 240
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property string deviceLabel: "Label"
    property string promptText: "Connecting this %@ opens:"
    property string selectedApp: "Item 1"
    property bool deleteAfterImport: true
    property bool keepOriginals: true

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#424141" : "#dbdbdb")
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Text {
        x: 18; y: 20; width: 204; height: 16
        text: root.deviceLabel; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 42; width: 200; height: 14
        text: root.promptText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 62; width: 200; height: 20; radius: 5; color: root.ctrlFill
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.selectedApp; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11 }
        Canvas {
            x: parent.width - 17; y: 4; width: 12; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = darkMode ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 4.5); ctx.lineTo(6, 2.0); ctx.lineTo(8.5, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 7.5); ctx.lineTo(6, 10.0); ctx.lineTo(8.5, 7.5); ctx.stroke()
            }
        }
    }

    Item {
        x: 20; y: 88; width: 200; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.deleteAfterImport ? root.chkOn : root.chkOff
            Canvas {
                visible: root.deleteAfterImport; anchors.fill: parent
                property color g: root.chkGlyph; onGChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = g; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Delete after import"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.deleteAfterImport = !root.deleteAfterImport }
    }

    Item {
        x: 20; y: 108; width: 160; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.keepOriginals ? root.chkOn : root.chkOff
            Canvas {
                visible: root.keepOriginals; anchors.fill: parent
                property color g: root.chkGlyph; onGChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = g; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Keep originals"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.keepOriginals = !root.keepOriginals }
    }
}
