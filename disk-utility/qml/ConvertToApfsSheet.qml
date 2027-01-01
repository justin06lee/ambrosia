import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia

// Convert to APFS progress & details sheet, pixel-matched to macOS 27.3 Disk
// Utility's SUConvertToAPFSSheet.nib (480×177 pt collapsed, true sRGB).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property real cardRadius: 16
    property alias cardItem: card

    property string diskName: qsTr("Disk")
    property string headingText: qsTr("Converting “%1” to APFS").arg(diskName)
    property real progress: 0
    property bool detailsOpen: false
    property bool finished: false
    property var logLines: []

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3e3e" : "#efefef"
    readonly property color ctrlPressed: dark ? "#454343" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? Theme.accent.bg : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color trackFill: dark ? "#3e3e3e" : "#f0f0f0"
    readonly property color trackRim: dark ? "#454545" : "#dfdfdf"
    readonly property color barFill: activeControls ? Theme.accent.bg : "#aaaaaa"
    readonly property color headingInk: dark ? "#fafafa" : "#060606"
    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chevronInk: dark ? "#808080" : "#bfbfbf"

    function start(name) {
        diskName = name || qsTr("Disk");
        progress = 0;
        detailsOpen = false;
        finished = true;
        logLines = [
            qsTr("Converting “%1” to APFS is not supported on Linux.").arg(diskName)
        ];
        visible = true;
    }

    function closeSheet() {
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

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
        width: 480
        height: sheet.detailsOpen ? 305 : 177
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

        // Heading ("Converting \"Disk\" to APFS", 92, 20, 368×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 20
            width: 368
            height: 16
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        // Progress bar (92, 70, 368×8 pt capsule).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 70
            width: 368
            height: 8
            radius: 4
            color: sheet.trackRim
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.trackFill
            }

            Item {
                anchors.left: parent.left
                y: 0
                width: Math.max(4, Math.min(parent.width, Math.round(parent.width * sheet.progress)))
                height: parent.height
                clip: true

                Rectangle {
                    anchors.left: parent.left
                    y: 0
                    width: Math.max(parent.height, parent.width)
                    height: parent.height
                    radius: 4
                    color: sheet.barFill
                }
            }
        }

        // Show Details disclosure toggle (20, 91).
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 91
            width: 120
            height: 16

            Canvas {
                id: apfsChev
                anchors.left: parent.left
                y: 1
                width: 13
                height: 13
                transform: Scale { origin.x: apfsChev.width / 2; xScale: (!sheet.detailsOpen && Theme.isRtl) ? -1 : 1 }
                property color ink: sheet.chevronInk
                property bool open: sheet.detailsOpen
                onInkChanged: requestPaint()
                onOpenChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    if (open) {
                        ctx.moveTo(2.5, 4.5);
                        ctx.lineTo(6.5, 8.5);
                        ctx.lineTo(10.5, 4.5);
                    } else {
                        ctx.moveTo(4.8, 2.5);
                        ctx.lineTo(8.8, 6.5);
                        ctx.lineTo(4.8, 10.5);
                    }
                    ctx.stroke();
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 23
                y: 0
                height: 14
                text: sheet.detailsOpen ? qsTr("Hide Details") : qsTr("Show Details")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                color: sheet.labelInk
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.detailsOpen = !sheet.detailsOpen
            }
        }

        // Expandable details table (20, 113, 440×128 pt when open).
        Rectangle {
            visible: sheet.detailsOpen
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 113
            width: 440
            height: 128
            radius: 4
            color: sheet.dark ? "#161616" : "#ffffff"
            border.width: 1
            border.color: sheet.dark ? "#353535" : "#e5e5e5"
            clip: true

            ListView {
                anchors.fill: parent
                anchors.margins: 4
                model: sheet.logLines
                clip: true
                delegate: Text {
                    required property string modelData
                    width: ListView.view.width
                    height: 18
                    text: modelData
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Normal
                    color: sheet.labelInk
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 11 })
                }
            }
        }

        // Cancel / Done button (394, height - 44, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 394
            y: parent.height - 44
            width: 66
            height: 24
            radius: 7
            color: sheet.finished
                ? (actionArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill)
                : (actionArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.finished ? qsTr("Done") : qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.finished ? sheet.primaryInk : sheet.btnInk
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: actionArea
                anchors.fill: parent
                onClicked: sheet.closeSheet()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.closeSheet(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.closeSheet()
    }


    FocusTrap {
        active: sheet.visible
        target: card
    }
}
