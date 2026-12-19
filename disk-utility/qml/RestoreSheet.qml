import QtQuick
import QtQuick.Effects
import Ambrosia

// Restore Volume sheet, pixel-matched to macOS 26 Disk Utility's
// SURestoreSheetController.nib (480×175 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string diskName: "Disk"
    property string headingText: "Would you like to restore to \"" + diskName + "\"?"
    property string bodyText: "\"" + diskName + "\" will be erased and replaced with the data on the volume selected below. Choose the volume you would like to restore to \"" + diskName + "\"."
    property var sourceOptions: []
    property string selectedSource: ""
    property bool restoreToNewVolume: false
    property string iconKind: "disk"
    property var onRestore: null
    property var onPickImage: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color chkOffFill: Theme.dark ? "#343434" : "#d5d5d5"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(icon, name, sources, cb) {
        iconKind = icon || "disk";
        diskName = name || "Disk";
        headingText = "Would you like to restore to \"" + diskName + "\"?";
        bodyText = "\"" + diskName + "\" will be erased and replaced with the data on the volume selected below. Choose the volume you would like to restore to \"" + diskName + "\".";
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
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 175
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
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

        // Heading (NSTextField x=90 + 2pt inset = 92, y=20, w=368, h=16)
        Text {
            x: 92
            y: 20
            width: 368
            height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Body text (NSTextField x=90 + 2pt inset = 92, y=44, w=368, h=42)
        Text {
            x: 92
            y: 44
            width: 368
            text: sheet.bodyText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Restore from:" label (NSTextField x=18 + 2pt = 20, y=99, w=82, h=16)
        Text {
            x: 20
            y: 99
            width: 82
            height: 16
            text: "Restore from:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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

            Text {
                x: 10
                width: parent.width - 28
                height: parent.height
                text: sheet.selectedSource
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Canvas {
                x: parent.width - 17.5
                y: 7
                width: 8
                height: 10
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.3;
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

            Text {
                anchors.centerIn: parent
                text: "Image…"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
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

        // "Restore to new volume" checkbox (x=110, y=135, 16×16)
        Item {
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

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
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

            Text {
                anchors.centerIn: parent
                text: "Restore"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: restoreArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
