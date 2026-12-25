import QtQuick
import QtQuick.Effects
import Ambrosia

// Erase Security Options 4-stop slider sheet, pixel-matched to macOS 27.3 Disk
// Utility's SUEraseSheetController.nib Security Options sheet (434×220 pt, true sRGB).
Item {
    id: sheet

    property bool dark: Theme.dark
    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card

    property int level: 0 // 0=Fastest, 1=2-pass, 2=3-pass DOE, 3=7-pass DOD
    property string detailOverride: ""
    property var onDone: null

    readonly property var descriptions: [
        "This option does not securely erase the files on the disk. A disk recovery application may be able to recover the files.",
        "This option writes a pass of random data and then a single pass of zeros over the entire disk. It erases the information used to access your files and writes over the data 2 times.",
        "This option is US Department of Energy (DOE) compliant for securely erasing magnetic media. It writes two passes of random data followed by a single pass of known data over the entire disk.",
        "This option meets the US Department of Defense (DOD) 5220-22 M standard for securely erasing magnetic media. It erases the information used to access your files and write over the data 7 times."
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
        level = Math.max(0, Math.min(3, initialLevel || 0));
        onDone = cb || null;
        visible = true;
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
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.accept()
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
        border.color: Theme.dark ? "#3e3e3e" : "#e0e0e0"
        layer.enabled: sheet.cardRadius > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Security Options", 20, 20.5, 394×16 pt, 13pt Bold).
        Text {
            x: 20
            y: 20.5
            width: 394
            height: 16
            text: "Security Options"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Intro (20, 44.5, 394×28 pt, 11pt Regular; wider in Dark 500 to keep exact 2-line wrap).
        Text {
            x: 20
            y: 44.5
            width: sheet.dark ? 406 : 394
            text: "These options specify how to erase the selected disk or volume to prevent recovery tools from accessing data."
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: sheet.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // 4-stop macOS 27.3 pill-knob slider (29.5, 80, 361.5×16 pt).
        Item {
            id: sliderBox
            x: 29.5
            y: 80
            width: 361.5
            height: 20

            // Track (y = 5 -> 85pt, h = 6pt, r = 3pt).
            Rectangle {
                x: 0
                y: 5
                width: parent.width
                height: 6
                radius: 3
                color: sheet.trackFill
            }

            // 4 tick dots below track (y = 14 -> 94pt, 2×2pt circles).
            Repeater {
                model: [10, 123, 236.5, 350.5]
                Rectangle {
                    required property real modelData
                    x: modelData
                    y: 14
                    width: 2
                    height: 2
                    radius: 1
                    color: sheet.tickFill
                }
            }

            // Pill knob (20×16 pt, radius 8, moves across 4 discrete stops).
            Rectangle {
                id: knob
                readonly property var stopXs: [0, 113.5, 227.5, 341.5]
                x: stopXs[sheet.level]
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
                    sheet.level = Math.round(t * 3);
                }
                onPressed: (mouse) => pick(mouse.x)
                onPositionChanged: (mouse) => { if (pressed) pick(mouse.x); }
            }
        }

        // "Fastest" & "Most Secure" labels (y = 104, 11pt Regular).
        Text {
            x: 20
            y: 104
            width: 60
            height: 14
            text: "Fastest"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: sheet.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 344
            y: 104
            width: 70
            height: 14
            text: "Most Secure"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: sheet.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        // Selected option explanation (20, 126.5, 382×42 pt, 11pt Regular; wider in Dark 500 to keep exact 3-line wrap).
        Text {
            x: 20
            y: 126.5
            width: sheet.dark ? 398 : 382
            text: sheet.detailOverride !== "" ? sheet.detailOverride : sheet.descriptions[sheet.level]
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: sheet.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // OK primary button (344, 176, 70×24 pt, radius 7).
        Rectangle {
            x: 344
            y: 176
            width: 70
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls || sheet.dark) ? 500 : 400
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

    Keys.onReturnPressed: sheet.accept()
    Keys.onEscapePressed: sheet.accept()
}
