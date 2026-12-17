import QtQuick
import QtQuick.Effects
import Ambrosia
import Photos

// File ▸ Choose Library…, pixel-matched to macOS 26 Photos'
// IPXLibraryChooserModal.nib (452×340 pt modal sheet).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool useAppIcon: true
    property bool showRows: true
    property alias cardItem: card

    property var libraries: [
        { name: "Photos Library", path: "~/Pictures", modified: "Today" }
    ]
    property int selectedIndex: -1

    readonly property bool hasSelection: selectedIndex >= 0 && selectedIndex < libraries.length

    signal chosen(string path)
    signal requestOtherLibrary()
    signal requestCreateNew()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSep: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color stripeFill: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color disabledFill: Theme.dark ? "#262626" : "#f5f5f5"
    readonly property color disabledInk: Theme.dark ? "#5c5c5c" : "#b6b6b6"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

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

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 452
        height: 340
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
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
            x: 20; y: 20; width: 64; height: 64; radius: 14
            color: "#ffffff"
            border.width: 0.5; border.color: "#d4d4d4"
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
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
                        ctx.ellipse(0, -13, 6.2, 11.5, 0, 0, Math.PI * 2);
                        ctx.fill();
                        ctx.restore();
                    }
                    ctx.restore();
                }
            }
        }

        // Heading & subtitle
        Text {
            x: 92; y: 24; width: 344
            text: "Choose Library"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Text {
            x: 92; y: 52; width: 350
            wrapMode: Text.WordWrap
            text: "Choose a photo library from the list, find another library on your computer, or create a new library."
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            lineHeight: 1.18
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Library list table (x=92, y=98, 340×144)
        Rectangle {
            x: 92; y: 98; width: 340; height: 144
            color: sheet.ground
            border.width: 1
            border.color: sheet.boxBorder

            // Header row (y=1..28)
            Item {
                x: 1; y: 1; width: parent.width - 2; height: 27
                Text {
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    text: "Library Name"
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    color: Theme.dark ? "#ffffff" : "#272727"
                    renderType: Text.NativeRendering
                }
                Rectangle { x: 225; y: 6; width: 1; height: 16; color: sheet.hdrSep }
                Text {
                    x: 231; anchors.verticalCenter: parent.verticalCenter
                    text: "Last Modified"
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                    color: Theme.dark ? "#ffffff" : "#272727"
                    renderType: Text.NativeRendering
                }
            }

            // Header bottom hairline (y=28..29.5 relative to y=98 -> 126..127.5)
            Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: sheet.hdrLine }
            Rectangle { x: 1; y: 29; width: parent.width - 2; height: 0.5; color: Theme.dark ? "#2e2e2e" : "#e5e5e5" }

            // Alternating 19 pt background stripes (rows 1, 3, 5 -> y=48, 86, 124 relative to y=98)
            Rectangle { x: 1; y: 48; width: parent.width - 2; height: 19; color: sheet.stripeFill }
            Rectangle { x: 1; y: 86; width: parent.width - 2; height: 19; color: sheet.stripeFill }
            Rectangle { x: 1; y: 124; width: parent.width - 2; height: 19; color: sheet.stripeFill }

            ListView {
                visible: sheet.showRows
                x: 1; y: 29.5; width: parent.width - 2; height: 113.5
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
                        x: 10; width: 210; elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: libRow.modelData.name
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: libRow.sel ? "#ffffff" : sheet.bodyInk
                        renderType: Text.NativeRendering
                    }
                    Text {
                        x: 231; width: 100; elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: libRow.modelData.modified
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: libRow.sel ? "#ffffff" : (Theme.dark ? "#9a9a9a" : "#707070")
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
            x: 92; y: 250; width: 340; elide: Text.ElideMiddle
            text: sheet.hasSelection ? sheet.libraries[sheet.selectedIndex].path : ""
            font.family: Theme.uiFont; font.pixelSize: 11
            color: Theme.dark ? "#9a9a9a" : "#707070"
            renderType: Text.NativeRendering
        }

        // Bottom buttons: Other Library…, Create New…, Choose Library
        Rectangle {
            x: 20; y: 294; width: 114; height: 24; radius: 6.5
            color: othMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Other Library..."
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: othMa; anchors.fill: parent; onClicked: { sheet.dismiss(); sheet.requestOtherLibrary(); } }
        }

        Rectangle {
            x: 199.5; y: 294; width: 104.5; height: 24; radius: 6.5
            color: crMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Create New..."
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: crMa; anchors.fill: parent; onClicked: { sheet.dismiss(); sheet.requestCreateNew(); } }
        }

        Rectangle {
            x: 316; y: 294; width: 116; height: 24; radius: 6.5
            color: !sheet.hasSelection
                ? sheet.disabledFill
                : (chMa.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : (sheet.activeControls ? "#017aff" : sheet.ctrlFill))
            Text {
                anchors.centerIn: parent
                text: "Choose Library"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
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
}
