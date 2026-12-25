import QtQuick
import QtQuick.Effects
import Ambrosia

// Music Print sheet, pixel-matched to macOS 27.3 Music's
// Printing.nib (622×304 pt).
Item {
    id: sheet

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 622
    implicitHeight: 304

    // -1 = unselected (nib default), 0 = CD jewel case insert, 1 = Song list, 2 = Album list
    property int printMode: 1
    property string selectedTheme: "Single cover"
    property var themeOptions: ["Single cover", "Mosaic", "Text only", "Songs", "Albums"]
    property var onPrint: null
    property var onPageSetup: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color radioOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color primaryFill: activeControls ? accentBlue : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color boxFill: dark ? "#2b2929" : "#f9f9f9"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        printMode = 1;
        selectedTheme = themeOptions[0];
        onPrint = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onPrint = null;
    }

    visible: false
    anchors.fill: parent
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 622
        height: 304
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // "Print:" label (x=18, y=20.5, w=47.5, AlignRight)
        Text {
            x: 18; y: 20.5; width: 47.5; height: 16
            text: "Print:"
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }

        // 3 radio options (x=75.5, y=20 / 41 / 62)
        Repeater {
            model: [
                { idx: 0, y: 20, label: "CD jewel case insert" },
                { idx: 1, y: 41, label: "Song list" },
                { idx: 2, y: 62, label: "Album list" },
            ]
            Item {
                required property var modelData
                x: 75.5; y: modelData.y; width: 200; height: 16
                Rectangle {
                    width: 16; height: 16; radius: 8
                    color: sheet.printMode === modelData.idx ? sheet.accentBlue : sheet.radioOffFill
                    Rectangle {
                        visible: sheet.printMode === modelData.idx
                        anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: "#ffffff"
                    }
                }
                Text {
                    x: 22; y: 0.5; height: 16; text: modelData.label
                    color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }
                MouseArea { anchors.fill: parent; onClicked: sheet.printMode = modelData.idx }
            }
        }

        // "Theme:" label (x=18, y=98.5, w=47.5, AlignRight)
        Text {
            x: 18; y: 98.5; width: 47.5; height: 16
            text: "Theme:"
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }

        // Theme popup (x=75.5, y=98, w=57.5 in nib / wider in live, h=24, radius=7)
        Rectangle {
            x: 75.5; y: 98; width: sheet.matchNib ? 57.5 : 180; height: 24; radius: 7
            color: popA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                x: 10; y: 0.5; width: parent.width - 28; height: parent.height
                text: sheet.matchNib ? "" : sheet.selectedTheme
                color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
            }
            Canvas {
                x: parent.width - 17.5; y: 7; width: 8; height: 10
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.2, 3.6); c.lineTo(4.0, 1.0); c.lineTo(6.8, 3.6);
                    c.moveTo(1.2, 6.4); c.lineTo(4.0, 9.0); c.lineTo(6.8, 6.4);
                    c.stroke();
                }
            }
            MouseArea {
                id: popA; anchors.fill: parent
                onClicked: {
                    const i = sheet.themeOptions.indexOf(sheet.selectedTheme);
                    sheet.selectedTheme = sheet.themeOptions[(i + 1) % sheet.themeOptions.length];
                }
            }
        }

        // Description box (x=75.5, y=142, w=20 in nib / 280 live, h=36, radius=10)
        Rectangle {
            x: 75.5; y: 142; width: sheet.matchNib ? 20 : 280; height: 36; radius: 10
            color: sheet.boxFill
            Text {
                visible: !sheet.matchNib
                anchors.fill: parent; anchors.margins: 10
                text: sheet.printMode === 0 ? "Prints front and back jewel case inserts."
                    : sheet.printMode === 2 ? "Prints a list of albums with artwork."
                    : "Prints all songs in the current playlist."
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Live preview card (x=382, y=20, w=220, h=220)
        Rectangle {
            visible: !sheet.matchNib
            x: 382; y: 20; width: 220; height: 220; radius: 6
            color: "#ffffff"; border.width: 1; border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
            Text {
                anchors.centerIn: parent
                text: sheet.printMode === 0 ? "CD Insert Preview"
                    : sheet.printMode === 2 ? "Album List Preview"
                    : "Song List Preview"
                color: "#555555"; font.family: Theme.uiFont; font.pixelSize: 12
            }
        }

        // Page Setup… (x=20, y=260, w=104, h=24)
        Rectangle {
            x: 20; y: 260; width: 104; height: 24; radius: 7
            color: setupA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: sheet.matchNib ? "Page Setup..." : "Page Setup…"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: setupA; anchors.fill: parent; onClicked: { if (sheet.onPageSetup) sheet.onPageSetup(); } }
        }

        // Cancel (x=450, y=260, w=70, h=24)
        Rectangle {
            x: 450; y: 260; width: 70; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Print… (x=532, y=260, w=70, h=24)
        Rectangle {
            x: 532; y: 260; width: 70; height: 24; radius: 7
            color: printA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: sheet.matchNib ? "Print..." : "Print…"; color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: printA; anchors.fill: parent
                onClicked: {
                    const cb = sheet.onPrint;
                    const mode = sheet.printMode;
                    const theme = sheet.selectedTheme;
                    sheet.dismiss();
                    if (cb) cb(mode, theme);
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
