import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Choose Library…, pixel-matched to macOS 27.3 Photos'
// IPXLibraryChooserModal.nib (452×340 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 452
    implicitHeight: 340
    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property bool useAppIcon: !matchNib
    property bool showRows: !matchNib
    property alias cardItem: card

    property var libraries: [
        { name: qsTr("Photos Library"), path: "~/Pictures", modified: qsTr("Today") }
    ]
    property int selectedIndex: -1

    readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < libraries.length

    signal chosen(string path)
    signal requestOtherLibrary()
    signal requestCreateNew()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSub: dark ? "#323232" : "#e8e8e8"
    readonly property color hdrSep: dark ? "#444444" : "#e5e5e5"
    readonly property color stripeFill: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color disabledFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open() {
        selectedIndex = libraries.length > 0 ? 0 : -1;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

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
        width: 452
        height: 340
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
        }

        // Photos rainbow flower app icon (x=20, y=20, 64×64)
        Rectangle {
            visible: sheet.useAppIcon
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 64; height: 64; radius: 14
            color: "#ffffff"
            border.width: 0.5; border.color: "#d4d4d4"
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    const petals = ["#ff9500", "#ffcc00", "#34c759", "#30b0c7", "#007aff", "#5856d6", "#af52de", "#ff3b30"];
                    ctx.save();
                    ctx.translate(32, 32);
                    for (let i = 0; i < 8; i++) {
                        ctx.save();
                        ctx.rotate(i * Math.PI / 4);
                        ctx.fillStyle = petals[i];
                        ctx.globalAlpha = 0.85;
                        ctx.beginPath();
                        ctx.ellipse(-6.2, -24.5, 12.4, 23.0);
                        ctx.fill();
                        ctx.restore();
                    }
                    ctx.restore();
                }
            }
        }

        // Blue folder icon in nib mode (x=20, y=20, 64×64)
        Canvas {
            visible: !sheet.useAppIcon
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 64; height: 64
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = "#48b6f3";
                ctx.beginPath();
                ctx.moveTo(4, 14);
                ctx.quadraticCurveTo(4, 9, 9, 9);
                ctx.lineTo(22, 9);
                ctx.quadraticCurveTo(26, 9, 28, 13);
                ctx.lineTo(55, 13);
                ctx.quadraticCurveTo(60, 13, 60, 18);
                ctx.lineTo(60, 48);
                ctx.quadraticCurveTo(60, 54, 54, 54);
                ctx.lineTo(10, 54);
                ctx.quadraticCurveTo(4, 54, 4, 48);
                ctx.closePath();
                ctx.fill();
                const grad = ctx.createLinearGradient(0, 17, 0, 54);
                grad.addColorStop(0.0, "#66cbfa");
                grad.addColorStop(1.0, "#41b2f0");
                ctx.fillStyle = grad;
                ctx.beginPath();
                ctx.roundedRect(4, 17, 56, 37, 5, 5);
                ctx.fill();
                ctx.strokeStyle = "rgba(255,255,255,0.35)";
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.moveTo(8, 17.5);
                ctx.lineTo(56, 17.5);
                ctx.stroke();
            }
        }

        // Heading & subtitle
        Text {
            anchors.left: parent.left; anchors.leftMargin: 92; y: 24.5; width: 344
            text: qsTr("Choose Library")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 92; y: 52.5; width: 344
            wrapMode: Text.WordWrap
            text: qsTr("Choose a photo library from the list, find another library on your computer, or create a new library.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Library list table (x=92, y=98, 340×144)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 92; y: 98; width: 340; height: 144
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.boxBorder

            // Header row (y=1..28)
            Item {
                anchors.left: parent.left; anchors.leftMargin: 1; y: 1; width: parent.width - 2; height: 27
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Library Name")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 225; y: 6; width: 1; height: 16; color: sheet.hdrSep }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 231; anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Last Modified")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                }
            }

            // Header bottom hairline (y=28..29.5 relative to y=98 -> 126..127.5)
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 28; width: parent.width - 2; height: 1; color: sheet.hdrLine }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 29; width: parent.width - 2; height: 0.5; color: sheet.hdrSub }

            // Alternating 19 pt background stripes (rows 1, 3, 5 -> y=48, 86, 124 relative to y=98)
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 48; width: parent.width - 2; height: 19; color: sheet.stripeFill }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 86; width: parent.width - 2; height: 19; color: sheet.stripeFill }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; y: 124; width: parent.width - 2; height: 19; color: sheet.stripeFill }

            ListView {
                visible: sheet.showRows
                anchors.left: parent.left; anchors.leftMargin: 1; y: 29.5; width: parent.width - 2; height: 113.5
                clip: true
                model: sheet.libraries
                delegate: Rectangle {
                    id: libRow
                    required property int index
                    required property var modelData
                    readonly property bool sel: index === sheet.selectedIndex
                    width: parent ? parent.width : 338
                    height: 19
                    color: sel ? "#017aff" : "transparent"

                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 10; width: 210; elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: libRow.modelData.name
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                        color: libRow.sel ? "#ffffff" : sheet.bodyInk
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 231; width: 100; elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: libRow.modelData.modified
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                        color: libRow.sel ? "#ffffff" : (sheet.dark ? "#9a9a9a" : "#707070")
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: sheet.selectedIndex = libRow.index
                        onDoubleClicked: {
                            sheet.selectedIndex = libRow.index;
                            const p = libRow.modelData.path;
                            sheet.dismiss();
                            sheet.chosen(p);
                        }
                    }
                }
            }
        }

        // Selected library path caption under table (at runtime)
        Text {
            visible: sheet.showRows && sheet.hasSelection
            anchors.left: parent.left; anchors.leftMargin: 92; y: 250; width: 340; elide: Text.ElideMiddle
            text: sheet.hasSelection ? sheet.libraries[sheet.selectedIndex].path : ""
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: sheet.dark ? "#9a9a9a" : "#707070"
            renderType: Text.NativeRendering
        }

        // Bottom buttons: Other Library…, Create New…, Choose Library
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 294; width: 114; height: 24; radius: 7
            color: othMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Other Library…")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: othMa; anchors.fill: parent; onClicked: { sheet.dismiss(); sheet.requestOtherLibrary(); } }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 200.5; y: 294; width: 104.5; height: 24; radius: 7
            color: crMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Create New…")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: crMa; anchors.fill: parent; onClicked: { sheet.dismiss(); sheet.requestCreateNew(); } }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 316; y: 294; width: 116; height: 24; radius: 7
            color: !sheet.hasSelection
                ? sheet.disabledFill
                : (chMa.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : (sheet.activeControls ? "#017aff" : sheet.ctrlFill))
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Choose Library")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.hasSelection
                    ? sheet.disabledInk
                    : (sheet.activeControls ? "#ffffff" : sheet.btnInk)
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: chMa; anchors.fill: parent; enabled: sheet.hasSelection
                onClicked: {
                    const p = sheet.libraries[sheet.selectedIndex].path;
                    sheet.dismiss();
                    sheet.chosen(p);
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
