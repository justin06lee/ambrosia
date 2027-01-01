import QtQuick
import QtQuick.Effects
import Ambrosia

// Erase Security Options 4-stop slider sheet, pixel-matched to macOS 27.3 Disk
// Utility's SUEraseSheetController.nib Security Options sheet (434×220 pt, true sRGB).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property bool dark: Theme.dark
    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card

    property int level: 0 // 0=Fastest (quick erase), 1=Zero-fill (single pass via UDisks2 erase="zero")
    property string detailOverride: ""
    property var onDone: null

    readonly property var descriptions: [
        qsTr("This option does not securely erase the files on the disk. A disk recovery application may be able to recover the files."),
        qsTr("This option writes a single pass of zeros over the entire disk before formatting. Multi-pass random, DOE, and DoD overwrites are not available.")
    ]

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3e3e" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? Theme.accent.bg : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color trackFill: dark ? "#424242" : "#ebebeb"
    readonly property color tickFill: dark ? "#5f5f5f" : "#b8b8b8"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(initialLevel, cb) {
        level = Math.max(0, Math.min(1, initialLevel > 0 ? 1 : 0));
        onDone = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onDone = null;
    }

    function accept() {
        const cb = onDone;
        const lvl = level;
        visible = false;
        onDone = null;
        if (cb) cb(lvl);
    }

    anchors.fill: parent
    visible: false
    z: 50

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 434
        height: 220
        radius: sheet.cardRadius
        color: sheet.ground
        border.width: sheet.cardRadius > 0 ? 1 : 0
        border.color: sheet.dark ? "#3e3e3e" : "#e0e0e0"
        layer.enabled: sheet.cardRadius > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Security Options", 20, 20.5, 394×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 394
            height: 16
            text: qsTr("Security Options")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Intro (20, 44.5, 394×28 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 44.5
            width: 394
            text: qsTr("These options specify how to erase the selected disk or volume to prevent recovery tools from accessing data.")
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Physical-LTR progression slider & end captions (Fastest -> Zero-fill).
        Item {
            anchors.left: parent.left
            anchors.right: parent.right
            y: 80
            height: 40
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

            // 4-stop macOS 27.3 pill-knob slider (29.5, 0, 361.5×16 pt).
            Item {
                id: sliderBox
                anchors.left: parent.left
                anchors.leftMargin: 29.5
                y: 0
                width: 361.5
                height: 20

                // Track (y = 5 -> 85pt, h = 6pt, r = 3pt).
                Rectangle {
                    anchors.left: parent.left
                    y: 5
                    width: parent.width
                    height: 6
                    radius: 3
                    color: sheet.trackFill
                }

                // 2 honest stops below track (0 = Fastest, 1 = Zero-fill 1-pass).
                Repeater {
                    model: [10, 350.5]
                    Rectangle {
                        required property real modelData
                        anchors.left: parent.left
                        anchors.leftMargin: modelData
                        y: 14
                        width: 2
                        height: 2
                        radius: 1
                        color: sheet.tickFill
                    }
                }

                // Pill knob (20×16 pt, radius 8, moves across the 2 backed stops).
                Rectangle {
                    id: knob
                    readonly property var stopXs: [0, 341.5]
                    anchors.left: parent.left
                    anchors.leftMargin: stopXs[Math.max(0, Math.min(1, sheet.level))]
                    y: 0
                    width: 20
                    height: 16
                    radius: 8
                    color: "#ffffff"
                    border.width: sheet.dark ? 0 : 0.5
                    border.color: "#ececec"
                }

                MouseArea {
                    anchors.fill: parent
                    function pick(mx) {
                        const t = Math.max(0, Math.min(1, (mx - 10) / (sliderBox.width - 20)));
                        sheet.level = Math.round(t);
                    }
                    onPressed: (mouse) => pick(mouse.x)
                    onPositionChanged: (mouse) => { if (pressed) pick(mouse.x); }
                }
            }

            // "Fastest" & "Zero-fill" labels (y = 24 -> card y = 104, 11pt Regular).
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 24
                width: 80
                height: 14
                text: qsTr("Fastest")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 24
                width: 90
                height: 14
                text: qsTr("Zero-fill")
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
            }
        }

        // Selected option explanation (20, 126.5, 382×42 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 126.5
            width: 382
            text: sheet.detailOverride !== "" ? sheet.detailOverride : sheet.descriptions[Math.max(0, Math.min(1, sheet.level))]
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // OK primary button (344, 176, 70×24 pt, radius 7).
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left
            anchors.leftMargin: 344
            y: 176
            width: 70
            height: 24
            radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            border.width: activeFocus ? 2 : 0
            border.color: "#93b3f7"
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.accept(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.accept(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.accept(); }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                color: sheet.primaryInk
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.accept()
            }
        }
    }

    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.accept(); }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

    FocusTrap {
        active: sheet.visible
        target: card
    }
}
