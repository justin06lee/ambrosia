import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia

// Convert to APFS progress & details sheet, pixel-matched to macOS 26 Disk
// Utility's SUConvertToAPFSSheet.nib (480×177 pt collapsed, expands with log).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property alias cardItem: card

    property string diskName: "Disk"
    property string headingText: "Converting \"" + diskName + "\" to APFS"
    property real progress: 0
    property bool detailsOpen: false
    property bool finished: false
    property var logLines: []

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color trackFill: Theme.dark ? "#303030" : "#f0f0f0"
    readonly property color trackRim: Theme.dark ? "#383838" : "#dfdfdf"
    readonly property color barFill: activeControls ? "#017aff" : "#aaaaaa"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"
    readonly property color chevronInk: Theme.dark ? "#808080" : "#bfbfbf"

    function start(name) {
        diskName = name || "Disk";
        progress = 0;
        detailsOpen = false;
        finished = false;
        logLines = [
            "Converting \"" + diskName + "\" to APFS",
            "Checking volume metadata…",
            "Creating APFS container and superblock…"
        ];
        visible = true;
        stepTimer.restart();
    }

    function closeSheet() {
        stepTimer.stop();
        visible = false;
    }

    Timer {
        id: stepTimer
        interval: 120
        repeat: true
        onTriggered: {
            sheet.progress = Math.min(1, sheet.progress + 0.08);
            if (sheet.progress >= 1) {
                stepTimer.stop();
                sheet.finished = true;
                sheet.logLines = sheet.logLines.concat(["Conversion to APFS completed successfully."]);
            }
        }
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
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 480
        height: sheet.detailsOpen ? 305 : 177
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
            shadowScale: 1
        }

        // Heading ("Converting \"Disk\" to APFS", 92, 20, 368×16 pt, 13pt Bold).
        Text {
            x: 92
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
        }

        // Progress bar (92, 70, 368×8 pt capsule).
        Rectangle {
            x: 92
            y: 70
            width: 368
            height: 8
            radius: 4
            color: sheet.trackFill
            border.width: 0.5
            border.color: sheet.trackRim
            clip: true

            Item {
                x: 0
                y: 0
                width: Math.max(4, Math.min(parent.width, Math.round(parent.width * sheet.progress)))
                height: parent.height
                clip: true

                Rectangle {
                    x: 0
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
            x: 20
            y: 91
            width: 120
            height: 16

            Canvas {
                x: 0
                y: 1
                width: 13
                height: 13
                property color ink: sheet.chevronInk
                property bool open: sheet.detailsOpen
                onInkChanged: requestPaint()
                onOpenChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.45;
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
                x: 23
                y: 0
                height: 14
                text: sheet.detailsOpen ? "Hide Details" : "Show Details"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                color: sheet.labelInk
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.detailsOpen = !sheet.detailsOpen
            }
        }

        // Expandable details table (20, 113, 440×128 pt when open).
        Rectangle {
            visible: sheet.detailsOpen
            x: 20
            y: 113
            width: 440
            height: 128
            radius: 4
            color: Theme.dark ? "#161616" : "#ffffff"
            border.width: 1
            border.color: Theme.dark ? "#353535" : "#e5e5e5"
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
                    color: sheet.labelInk
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }

        // Cancel / Done button (394, height - 44, 66×24 pt, radius 6).
        Rectangle {
            x: 394
            y: parent.height - 44
            width: 66
            height: 24
            radius: 6
            color: sheet.finished
                ? (actionArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill)
                : (actionArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                text: sheet.finished ? "Done" : "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.finished ? sheet.primaryInk : sheet.btnInk
            }

            MouseArea {
                id: actionArea
                anchors.fill: parent
                onClicked: sheet.closeSheet()
            }
        }
    }

    Keys.onEscapePressed: sheet.closeSheet()
}
