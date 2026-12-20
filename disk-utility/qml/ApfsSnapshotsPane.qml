import QtQuick
import Ambrosia

// Disk Utility APFS Snapshots table pane (824x150 pt, measured offscreen
// from macOS 27.3 Disk Utility.app SUAPFSSnapshotInfoController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property var snapshots: []
    property string statusText: "<DNL>"

    signal addSnapshotRequested()
    signal removeSnapshotRequested()
    signal actionMenuRequested()

    implicitWidth: 824
    implicitHeight: 150

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrSep: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#343434" : "#ffffff"
    readonly property color colTick: dark ? "#414141" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3e3e3e" : "#efefef"
    readonly property color btnPressed: dark ? "#4e4e4e" : "#dcdcdc"
    readonly property color segDiv: dark ? "#686868" : "#c4c4c4"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 0; y: 0
            text: "APFS Snapshots"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Table box (0, 24, 824x94)
        Rectangle {
            x: 0; y: 24
            width: 824; height: 94
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim

            Text { x: 11; y: 8; text: "Name"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }
            Text { x: 317; y: 8; text: "Date Created"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }
            Text { x: 477; y: 8; text: "Tidemark"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }
            Text { x: 565; y: 8; text: "Size"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }
            Text { x: 643; y: 8; text: "Kind"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 600; renderType: Text.NativeRendering }

            // Column divider ticks (308, 468, 556, 634, 774)
            Repeater {
                model: [308, 468, 556, 634, 774]
                delegate: Rectangle {
                    required property real modelData
                    x: modelData; y: 7
                    width: 1; height: 16
                    color: root.colTick
                }
            }

            Rectangle { x: 1; y: 28; width: 822; height: 1; color: root.hdrSep }
            Rectangle { visible: root.dark; x: 1; y: 29; width: 822; height: 0.5; color: root.hdrSubSep }

            ListView {
                x: 1; y: 30; width: 822; height: 63; clip: true
                model: root.snapshots
                delegate: Item {
                    required property var modelData
                    width: ListView.view.width; height: 20
                    Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: modelData.name || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                    Text { x: 316; anchors.verticalCenter: parent.verticalCenter; text: modelData.date || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                    Text { x: 476; anchors.verticalCenter: parent.verticalCenter; text: modelData.tidemark || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                    Text { x: 564; anchors.verticalCenter: parent.verticalCenter; text: modelData.size || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                    Text { x: 642; anchors.verticalCenter: parent.verticalCenter; text: modelData.kind || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering }
                }
            }
        }

        // + | - segmented control (0, 126, 64x24, r=7)
        Rectangle {
            x: 0; y: 126; width: 64; height: 24; radius: 7
            color: root.btnBg
            Rectangle { x: 11; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            Rectangle { x: 15.375; y: 7; width: 1.25; height: 10; radius: 0.5; color: root.ink }
            Rectangle { x: 31.5; y: 5; width: 1; height: 14; color: root.segDiv }
            Rectangle { x: 43; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            MouseArea { x: 0; y: 0; width: 32; height: 24; onClicked: root.addSnapshotRequested() }
            MouseArea { x: 32; y: 0; width: 32; height: 24; onClicked: root.removeSnapshotRequested() }
        }

        // Ellipsis-circle + chevron action menu button (72, 126, 62.5x24, r=7)
        Rectangle {
            x: 72; y: 126; width: 62.5; height: 24; radius: 7
            color: actMa.pressed ? root.btnPressed : root.btnBg
            Canvas {
                anchors.fill: parent
                property color s: root.ink
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = s;
                    c.fillStyle = s;
                    c.lineWidth = 1.2;
                    // Circle
                    c.beginPath();
                    c.arc(20, 12, 6.2, 0, Math.PI * 2);
                    c.stroke();
                    // Three dots
                    for (var i = -1; i <= 1; i++) {
                        c.beginPath();
                        c.arc(20 + i * 3.0, 12, 0.9, 0, Math.PI * 2);
                        c.fill();
                    }
                    // Down chevron
                    c.lineWidth = 1.3;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(45.5, 10.2);
                    c.lineTo(49.0, 13.8);
                    c.lineTo(52.5, 10.2);
                    c.stroke();
                }
            }
            MouseArea { id: actMa; anchors.fill: parent; onClicked: root.actionMenuRequested() }
        }

        // Centered status text (y=131, 11pt)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 131
            text: root.statusText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
    }
}
