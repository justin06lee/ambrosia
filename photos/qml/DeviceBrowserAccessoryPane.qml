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
    property bool activeControls: true
    property string deviceLabel: "Label"
    property string promptText: "Connecting this %@ opens:"
    property string selectedApp: "Pictures"
    property bool deleteAfterImport: true
    property bool keepOriginals: true

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#424141" : "#dbdbdb")
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Text {
        x: 18; y: 20.5; width: 204; height: 16
        text: root.deviceLabel; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 42.5; width: 200; height: 14
        text: root.promptText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 62; width: 200; height: 20; radius: 5; color: root.ctrlFill
        Canvas {
            x: 10.5; y: 3.5; width: 15; height: 13
            onPaint: {
                var c = getContext("2d"); if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#4ab5ed";
                c.beginPath(); c.roundedRect(0.5, 0.5, 6, 3.5, 1.2, 1.2); c.fill();
                c.beginPath(); c.roundedRect(0.5, 2.0, 14, 10.5, 2, 2); c.fill();
                var g = c.createLinearGradient(0, 3.5, 0, 12.5);
                g.addColorStop(0, "#70d0fb"); g.addColorStop(1, "#3baee9");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(0.5, 3.5, 14, 9, 2, 2); c.fill();
            }
        }
        Text {
            x: 28.5; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            text: root.selectedApp; color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 16.5; y: 4; width: 11; height: 12
            property color chevInk: root.ctrlInk
            onChevInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = chevInk; ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 4.6); ctx.lineTo(5.5, 2.0); ctx.lineTo(8.2, 4.6);
                ctx.moveTo(2.8, 7.4); ctx.lineTo(5.5, 10.0); ctx.lineTo(8.2, 7.4);
                ctx.stroke();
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
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = g; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke();
                }
            }
        }
        Text {
            x: 18.5; y: 0.5; height: 14; text: "Delete after import"; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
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
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = g; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke();
                }
            }
        }
        Text {
            x: 18.5; y: 0.5; height: 14; text: "Keep originals"; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.keepOriginals = !root.keepOriginals }
    }
}
