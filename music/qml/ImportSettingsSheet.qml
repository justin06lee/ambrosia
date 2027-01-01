import QtQuick
import QtQuick.Effects
import Ambrosia

// Settings ▸ Files ▸ Import Settings…, pixel-matched to macOS 27.3 Music's
// ImportSettings.nib (544×328 pt sheet: Import Using & Setting pop-ups,
// Details recessed card, Audio CD error correction checkbox + caption,
// Apple Music note, ? help button, Cancel and OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property bool showValues: true
    property alias cardItem: card
    implicitWidth: 544
    implicitHeight: 321
    property string encoder: "AAC Encoder"
    property string quality: "High Quality (256 kbps)"
    property bool errorCorrection: false
    property string openMenu: ""
    property bool helpOpen: false
    signal saved(string encoder, string quality, bool errorCorrection)
    signal customRequested(string kind)

    readonly property var encoders: [
        "AAC Encoder",
        "AIFF Encoder",
        "Apple Lossless Encoder",
        "MP3 Encoder",
        "WAV Encoder"
    ]
    readonly property var qualities: encoder === "Apple Lossless Encoder"
        ? ["Automatic"]
        : (encoder === "AIFF Encoder" || encoder === "WAV Encoder")
            ? ["Automatic", "44.100 kHz, 16-bit, Stereo", "48.000 kHz, 24-bit, Stereo", "Custom…"]
            : ["High Quality (256 kbps)", "iTunes Plus", "Good Quality (128 kbps)", "Spoken Podcast", "Custom…"]

    readonly property string detailsText: {
        if (encoder === "Apple Lossless Encoder")
            return "Automatic sample rate, sample size, and channels. Lossless compression preserves original audio quality.";
        if (encoder === "AIFF Encoder" || encoder === "WAV Encoder")
            return quality + ". Uncompressed PCM audio suitable for archival and editing.";
        if (encoder === "MP3 Encoder")
            return quality + ", 44.100 kHz, Stereo. Broadly compatible compressed audio.";
        return quality + ", 44.100 kHz, Stereo, Optimized for MMX/SSE2. High-efficiency audio encoding.";
    }

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color detailFill: dark ? "#2b2929" : "#f9f9f9"
    readonly property color chkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color secInk: dark ? "#a5a5a5" : "#555555"

    function open(curEnc, curQual, curErr) {
        encoder = curEnc || "AAC Encoder";
        quality = curQual || "High Quality (256 kbps)";
        errorCorrection = !!curErr;
        openMenu = "";
        helpOpen = false;
        visible = true;
    }

    function dismiss() {
        openMenu = "";
        helpOpen = false;
        visible = false;
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.openMenu !== "") sheet.openMenu = "";
            else sheet.dismiss();
        }
    }

    function submit() {
        openMenu = "";
        helpOpen = false;
        visible = false;
        saved(encoder, quality, errorCorrection);
    }

    anchors.fill: parent
    visible: false
    z: 50

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 544
        height: 321
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: {
                sheet.openMenu = "";
                sheet.helpOpen = false;
            }
        }

        component PopField: Rectangle {
            id: pf
            property string value: ""
            property string menuKey: ""
            anchors.left: parent.left; anchors.leftMargin: 167; width: 251; height: 24; radius: 7
            color: pfMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                visible: sheet.showValues
                anchors.left: parent.left; anchors.leftMargin: 11.5
                anchors.right: parent.right; anchors.rightMargin: 20.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                elide: Text.ElideRight
                text: pf.value
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            Canvas {
                anchors.right: parent.right; anchors.rightMargin: 8; y: 4.5
                width: 12; height: 15
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0);
                    ctx.lineTo(6.0, 2.8);
                    ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4);
                    ctx.lineTo(6.0, 12.6);
                    ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: pfMa
                anchors.fill: parent
                onClicked: {
                    sheet.helpOpen = false;
                    sheet.openMenu = (sheet.openMenu === pf.menuKey) ? "" : pf.menuKey;
                }
            }
        }

        // Import Using row
        Text {
            anchors.left: parent.left; anchors.leftMargin: 13; y: 14.5; width: 150
            horizontalAlignment: Text.AlignRight
            text: qsTr("Import Using:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        PopField { y: 10; value: sheet.encoder; menuKey: "encoder" }

        // Setting row
        Text {
            anchors.left: parent.left; anchors.leftMargin: 13; y: 49.5; width: 150
            horizontalAlignment: Text.AlignRight
            text: qsTr("Setting:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        PopField { y: 45; value: sheet.quality; menuKey: "quality" }

        // Details label + recessed card (x=169, y=91, w=274, h=53, r=10)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 168; y: 77.5
            text: qsTr("Details")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 169; y: 91; width: 274; height: 53; radius: 10
            color: sheet.detailFill
            Text {
                visible: sheet.showValues
                anchors.fill: parent
                anchors.leftMargin: 10; anchors.rightMargin: 10
                anchors.topMargin: 8; anchors.bottomMargin: 8
                wrapMode: Text.WordWrap
                text: sheet.detailsText
                font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 10 })
                color: sheet.secInk
                renderType: Text.NativeRendering
            }
        }

        // Audio CD error correction checkbox (x=167, y=157)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 167; y: 157; width: 350; height: 16
            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.errorCorrection ? (sheet.dark ? "#0d7eff" : "#0078fb") : sheet.chkFill
                Canvas {
                    visible: sheet.errorCorrection
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = "#ffffff";
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22.5
                anchors.right: parent.right; elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Use error correction when reading Audio CDs")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sheet.errorCorrection = !sheet.errorCorrection
            }
        }

        // Caption under checkbox (x=186, y=177.5, w=282, 11 pt)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 186; y: 177.5; width: 282
            wrapMode: Text.WordWrap
            text: qsTr("Use this option if you experience problems with the audio quality from Audio CDs. This may reduce the speed of importing.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Note (x=167, y=229.5, w=304, 11 pt)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 167; y: 229.5; width: 304
            wrapMode: Text.WordWrap
            text: qsTr("Note: These settings do not apply to songs downloaded from Apple Music or the iTunes Store.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Circular ? help button (x=20, y=277, 24×24, r=12)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 277; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: {
                    sheet.openMenu = "";
                    sheet.helpOpen = !sheet.helpOpen;
                }
            }
        }

        Rectangle {
            visible: sheet.helpOpen
            z: 30
            anchors.left: parent.left; anchors.leftMargin: 20; y: 228; width: 260; height: 42; radius: 8
            color: sheet.dark ? "#2c2c2c" : "#f9f9f9"
            border.width: 1; border.color: sheet.dark ? "#4a4a4a" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                text: qsTr("Choose the audio format and bitrate used when importing CDs or converting files.")
                wrapMode: Text.WordWrap
                font.family: Theme.uiFont; font.pixelSize: 10; color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Cancel button (x=348, y=277.5, w=84, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 348; y: 277.5; width: 84; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=440, y=277.5, w=84, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 440; y: 277.5; width: 84; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }

        // Shared dropdown menu
        Rectangle {
            readonly property var menuConfig: {
                if (sheet.openMenu === "encoder") return { leftMargin: 167, y: 43, w: 251, cur: sheet.encoder, items: sheet.encoders, pick: (v) => { sheet.encoder = v; sheet.quality = sheet.qualities[0]; } };
                if (sheet.openMenu === "quality") return {
                    leftMargin: 167, y: 78, w: 251, cur: sheet.quality, items: sheet.qualities,
                    pick: (v) => {
                        if (v === "Custom…") {
                            const kind = sheet.encoder === "MP3 Encoder" ? "mp3"
                                : (sheet.encoder === "AIFF Encoder" || sheet.encoder === "WAV Encoder") ? "pcm" : "aac";
                            sheet.customRequested(kind);
                        } else {
                            sheet.quality = v;
                        }
                    }
                };
                return null;
            }
            visible: menuConfig !== null
            z: 35
            anchors.left: parent.left
            anchors.leftMargin: menuConfig ? menuConfig.leftMargin : 0
            y: menuConfig ? menuConfig.y : 0
            width: menuConfig ? menuConfig.w : 100
            height: popCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: popCol
                anchors.left: parent.left; anchors.leftMargin: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: parent.parent.menuConfig ? parent.parent.menuConfig.items : []
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 18; anchors.right: parent.right; anchors.rightMargin: 6; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: parent.parent.parent.menuConfig && modelData === parent.parent.parent.menuConfig.cur
                            anchors.left: parent.left; anchors.leftMargin: 5; anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (parent.parent.parent.menuConfig)
                                    parent.parent.parent.menuConfig.pick(modelData);
                                sheet.openMenu = "";
                            }
                        }
                    }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.openMenu !== ""
        target: card
    }
}
