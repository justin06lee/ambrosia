import QtQuick
import QtQuick.Effects
import Ambrosia

// Music Print sheet, pixel-matched to macOS 27.3 Music's
// Printing.nib (622×304 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 622
    implicitHeight: 304

    // -1 = unselected (nib default), 0 = CD jewel case insert, 1 = Song list, 2 = Album list
    property int printMode: 1
    property string selectedTheme: "Single cover"
    property var themeOptions: [
        { text: qsTr("Single cover"), value: "Single cover" },
        { text: qsTr("Mosaic"), value: "Mosaic" },
        { text: qsTr("Text only"), value: "Text only" },
        { text: qsTr("Songs"), value: "Songs" },
        { text: qsTr("Albums"), value: "Albums" }
    ]
    property var onPrint: null
    property var onPageSetup: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color radioOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color accentBlue: "#017aff"
    readonly property color primaryFill: activeControls ? accentBlue : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color boxFill: dark ? "#2b2929" : "#f9f9f9"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        printMode = 1;
        selectedTheme = "Single cover";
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

        // "Print:" label (x=18, y=20.5, w=47, AlignRight)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 18; y: 20.5; width: 47; height: 16
            text: qsTr("Print:")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }

        // 3 radio options (x=75.5, y=20 / 41 / 62)
        Repeater {
            model: [
                { idx: 0, y: 20, label: qsTr("CD jewel case insert") },
                { idx: 1, y: 41, label: qsTr("Song list") },
                { idx: 2, y: 62, label: qsTr("Album list") },
            ]
            Item {
                required property var modelData
                anchors.left: parent.left; anchors.leftMargin: 75.5; y: modelData.y; width: 200; height: 16
                Rectangle {
                    anchors.left: parent.left
                    width: 16; height: 16; radius: 8
                    color: sheet.printMode === modelData.idx ? sheet.accentBlue : sheet.radioOffFill
                    Rectangle {
                        visible: sheet.printMode === modelData.idx
                        anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: "#ffffff"
                    }
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16; text: modelData.label
                    color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                }
                MouseArea { anchors.fill: parent; onClicked: sheet.printMode = modelData.idx }
            }
        }

        // "Theme:" label (x=18, y=98.5, w=47.5, AlignRight)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 18; y: 98.5; width: 47.5; height: 16
            text: qsTr("Theme:")
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }

        // Theme popup (x=75.5, y=98, w=57.5 in nib / wider in live, h=24, radius=7)
        PopupButton {
            id: themePop
            objectName: "musicPrintThemePopup"
            anchors.left: parent.left; anchors.leftMargin: 75.5; y: 98; width: sheet.matchNib ? 57.5 : 180; height: 24; radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Theme")
            items: sheet.themeOptions
            current: sheet.matchNib ? "" : sheet.selectedTheme
            onChosen: (v) => sheet.selectedTheme = String(v || sheet.selectedTheme)
        }

        // Description box (x=75.5, y=142, w=20 in nib / 280 live, h=36, radius=10)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 75.5; y: 142; width: sheet.matchNib ? 20 : 280; height: 36; radius: 10
            color: sheet.boxFill
            Text {
                visible: !sheet.matchNib
                anchors.fill: parent; anchors.margins: 10
                text: sheet.printMode === 0 ? qsTr("Prints front and back jewel case inserts.")
                    : sheet.printMode === 2 ? qsTr("Prints a list of albums with artwork.")
                    : qsTr("Prints all songs in the current playlist.")
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Live preview card (x=382, y=20, w=220, h=220)
        Rectangle {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 382; y: 20; width: 220; height: 220; radius: 6
            color: "#ffffff"; border.width: 1; border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
            Text {
                anchors.centerIn: parent
                text: sheet.printMode === 0 ? qsTr("CD Insert Preview")
                    : sheet.printMode === 2 ? qsTr("Album List Preview")
                    : qsTr("Song List Preview")
                color: "#555555"; font.family: Theme.uiFont; font.pixelSize: 12
            }
        }

        // Page Setup… (x=20, y=260, w=104, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 260; width: 104; height: 24; radius: 7
            color: setupA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: sheet.matchNib ? "Page Setup..." : qsTr("Page Setup…"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: setupA; anchors.fill: parent; onClicked: { if (sheet.onPageSetup) sheet.onPageSetup(); } }
        }

        // Cancel (x=450, y=260, w=70, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 450; y: 260; width: 70; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Print… (x=532, y=260, w=70, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 532; y: 260; width: 70; height: 24; radius: 7
            color: printA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: sheet.matchNib ? "Print..." : qsTr("Print…"); color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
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

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: themePop.menuOpen
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!themePop.menuOpen) dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !themePop.menuOpen
        onActivated: sheet.dismiss()
    }

}
