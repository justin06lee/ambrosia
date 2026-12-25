import QtQuick
import Ambrosia

// Disk Utility RAID Assistant Properties step pane (485x325 pt, measured
// offscreen from macOS 27.3 Disk Utility.app SURAIDPropertiesController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string volumeName: ""
    property string formatLabel: matchNib ? "DNL" : "APFS"
    property string raidTypeLabel: matchNib ? "<DNL>" : "Striped (RAID 0)"
    property string capacityLabel: matchNib ? "<DNL>" : "0 bytes"
    property string chunkSizeLabel: matchNib ? "DNL" : "32 KB"
    property bool autoRebuild: true
    property bool activeControls: false

    implicitWidth: 485
    implicitHeight: 325

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#414141" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3e3e3e" : "#efefef"
    readonly property color chkOn: activeControls ? (dark ? "#067eff" : "#0078f9") : (dark ? "#4e4e4e" : "#e2e2e2")
    readonly property color chkOff: dark ? "#424242" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 20.5; width: root.dark ? 436 : 420
            wrapMode: Text.WordWrap
            text: "Choose a name, filesystem format, and chunk (block) size, for the RAID volume."
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            renderType: Text.NativeRendering
        }

        Text { x: 73.5; y: 82; width: 72.5; horizontalAlignment: Text.AlignRight; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Rectangle {
            x: 153; y: 77; width: 258; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.volumeName; onTextEdited: root.volumeName = text
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; clip: true
            }
        }

        Text { x: 73.5; y: 114; width: 72.5; horizontalAlignment: Text.AlignRight; text: "Format:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Rectangle {
            x: 154; y: 110; width: 256; height: 24; radius: 7; color: root.btnBg
            Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.formatLabel; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            Canvas {
                x: parent.width - 17; y: 6; width: 9; height: 12
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.75; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.5, 4.2); c.lineTo(4.5, 1.4); c.lineTo(7.5, 4.2);
                    c.moveTo(1.5, 7.8); c.lineTo(4.5, 10.6); c.lineTo(7.5, 7.8);
                    c.stroke();
                }
            }
        }

        Text { x: 73.5; y: 142.5; width: 72.5; horizontalAlignment: Text.AlignRight; text: "Type:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Text { x: 154; y: 142.5; text: root.raidTypeLabel; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

        Text { x: 73.5; y: 166.5; width: 72.5; horizontalAlignment: Text.AlignRight; text: "Capacity:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Text { x: 154; y: 166.5; text: root.capacityLabel; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

        Text { x: 73.5; y: 194; width: 72.5; horizontalAlignment: Text.AlignRight; text: "Chunk size:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        Rectangle {
            x: 154; y: 190; width: 74; height: 24; radius: 7; color: root.btnBg
            Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.chunkSizeLabel; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            Canvas {
                x: parent.width - 17; y: 6; width: 9; height: 12
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.75; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.5, 4.2); c.lineTo(4.5, 1.4); c.lineTo(7.5, 4.2);
                    c.moveTo(1.5, 7.8); c.lineTo(4.5, 10.6); c.lineTo(7.5, 7.8);
                    c.stroke();
                }
            }
        }

        // Automatically rebuild checkbox
        Item {
            x: 154; y: 222; width: 200; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.autoRebuild ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.autoRebuild; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0; text: "Automatically rebuild"; color: root.cbInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.autoRebuild = !root.autoRebuild }
        }

        Text {
            x: 20; y: 263.5; width: root.dark ? 464 : 448
            wrapMode: Text.WordWrap
            text: "For best performance, choose a chunk size that matches the size of the data you're accessing. For example, video processing may access large chunks of data, but a database may access smaller chunks."
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            renderType: Text.NativeRendering
        }
    }
}
