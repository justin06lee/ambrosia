import QtQuick
import QtQuick.Effects
import Ambrosia

// Restore Volume sheet, pixel-matched to macOS 27.3 Golden Gate Disk Utility
// (480×175 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showNewVolumeOption: true
    property alias cardItem: card

    property string diskName: "Disk"
    property string headingText: "Would you like to restore to \"" + diskName + "\"?"
    property string bodyText: "\"" + diskName + "\" will be erased and replaced with the data from the volume selected below. You can't undo this action. Choose the volume you would like to restore to \"" + diskName + "\"."
    property var sourceOptions: []
    property string selectedSource: ""
    property bool restoreToNewVolume: false
    property string iconKind: "image"
    property var onRestore: null
    property var onPickImage: null

    readonly property color ground: dark ? "#2b2828" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3b3b" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4949" : "#dcdcdc"
    readonly property color chkOffFill: dark ? "#424040" : "#ebebeb"
    readonly property color accentBlue: Theme.accent.bg
    readonly property color headingInk: dark ? "#fbfbfb" : "#262626"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"

    function open(icon, name, sources, cb) {
        iconKind = icon || "image";
        diskName = name || "Disk";
        headingText = "Restore to \u201c" + diskName + "\u201d?";
        bodyText = "\u201c" + diskName + "\u201d will be erased and replaced with the data from the volume selected below. You can\u2019t undo this action. Choose the volume you would like to restore to \u201c" + diskName + "\u201d.";
        sourceOptions = (sources && sources.length > 0) ? sources : ["No volumes available"];
        selectedSource = sourceOptions[0] || "";
        restoreToNewVolume = false;
        onRestore = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onRestore = null;
    }

    function submit() {
        const cb = onRestore;
        const src = selectedSource;
        const toNew = restoreToNewVolume;
        dismiss();
        if (cb)
            cb(src, toNew);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 480
        height: 175
        anchors.centerIn: parent
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: (sheet.matchNib || !sheet.dark) ? 0 : 1
        border.color: "#454242"
        clip: true

        // 64×64 volume/disk icon slot (x=20, y=20)
        DiskIcon {
            x: 20
            y: 20
            width: 64
            height: 64
            kind: sheet.iconKind
            visible: !sheet.matchNib
        }

        // Heading (NSTextField x=90 + 2pt inset = 92, y=20.5, w=368, h=16)
        Text {
            x: 92
            y: 20.5
            width: 368
            height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Body text (NSTextField x=90 + 2pt inset = 92, y=44.5, w=368, h=42)
        Text {
            x: 92
            y: 44.5
            width: 368
            textFormat: Text.PlainText
            text: sheet.bodyText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Restore from:" label (NSTextField x=18 + 2pt = 20, y=99.5, w=82, h=16)
        Text {
            x: 20
            y: 99.5
            width: 82
            height: 16
            text: "Restore from:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Source popup (x=110, y=95, w=270.5, h=24)
        Rectangle {
            x: 110
            y: 95
            width: 270.5
            height: 24
            radius: 6
            color: popArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            // Small drive badge inside source popup (x=13, y=5, 13×14 pt)
            Rectangle {
                visible: !sheet.matchNib
                x: 13
                y: 5
                width: 12
                height: 14
                radius: 2
                color: sheet.dark ? "#b2b2b6" : "#b8b8bc"
                border.width: 0.5
                border.color: Qt.rgba(0, 0, 0, 0.25)
                Rectangle {
                    y: parent.height - 3
                    width: parent.width
                    height: 3
                    bottomLeftRadius: 2
                    bottomRightRadius: 2
                    color: "#7e7e84"
                }
            }

            Text {
                x: 30
                y: 0.5
                width: parent.width - 50
                height: parent.height
                text: sheet.selectedSource
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 17
                y: 7.25
                width: 8
                height: 10
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.4;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.2, 3.6);
                    c.lineTo(4.0, 1.0);
                    c.lineTo(6.8, 3.6);
                    c.moveTo(1.2, 6.4);
                    c.lineTo(4.0, 9.0);
                    c.lineTo(6.8, 6.4);
                    c.stroke();
                }
            }

            MouseArea {
                id: popArea
                anchors.fill: parent
                onClicked: {
                    if (sheet.sourceOptions.length > 0) {
                        const i = sheet.sourceOptions.indexOf(sheet.selectedSource);
                        sheet.selectedSource = sheet.sourceOptions[(i + 1) % sheet.sourceOptions.length];
                    }
                }
            }
        }

        // "Image…" button (x=388.5, y=95, w=71.5, h=24)
        Rectangle {
            x: 388.5
            y: 95
            width: 71.5
            height: 24
            radius: 6
            color: imgArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Image..."
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: imgArea
                anchors.fill: parent
                onClicked: {
                    if (sheet.onPickImage)
                        sheet.onPickImage();
                }
            }
        }

        // "Restore to new volume" checkbox (shown when restoring container / optional)
        Item {
            visible: sheet.showNewVolumeOption
            x: 110
            y: 135
            width: 175
            height: 16

            Rectangle {
                width: 16
                height: 16
                radius: 4.5
                color: sheet.restoreToNewVolume ? sheet.accentBlue : sheet.chkOffFill

                Canvas {
                    anchors.fill: parent
                    visible: sheet.restoreToNewVolume
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = "#ffffff";
                        c.lineWidth = 1.7;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(4.0, 8.3);
                        c.lineTo(6.8, 11.2);
                        c.lineTo(12.0, 4.8);
                        c.stroke();
                    }
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: "Restore to new volume"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.restoreToNewVolume = !sheet.restoreToNewVolume
            }
        }

        // "Cancel" button (x=305, y=131, w=71.5, h=24)
        Rectangle {
            x: 305
            y: 131
            width: 71.5
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // "Restore" button (x=388.5, y=131, w=71.5, h=24)
        Rectangle {
            x: 388.5
            y: 131
            width: 71.5
            height: 24
            radius: 6
            color: restoreArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.a11yRim

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                anchors.verticalCenterOffset: 0.5
                text: "Restore"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(13)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: restoreArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Keys.onReturnPressed: submit()
    Keys.onEnterPressed: submit()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
