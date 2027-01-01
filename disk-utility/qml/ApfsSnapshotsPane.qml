import QtQuick
import Ambrosia

// Disk Utility APFS Snapshots table pane (824x150 pt, measured offscreen
// from macOS 27.3 Disk Utility.app SUAPFSSnapshotInfoController.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property var snapshots: []
    property int selectedIndex: -1
    property string statusText: snapshots.length === 0 ? qsTr("No snapshots on this volume") : (snapshots.length === 1 ? qsTr("1 snapshot") : qsTr("%1 snapshots").arg(snapshots.length))

    signal addSnapshotRequested()
    signal removeSnapshotRequested()
    signal actionMenuRequested()

    implicitWidth: 824
    implicitHeight: 150

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrSep: dark ? "#3e3e3e" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#323232" : "#e8e8e8"
    readonly property color colTick: dark ? "#444444" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3e3e3e" : "#efefef"
    readonly property color btnPressed: dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            anchors.left: parent.left; y: 0
            text: qsTr("APFS Snapshots")
            color: root.titleInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Table box (0, 24, responsive width × 94)
        Rectangle {
            id: tableBox
            anchors.left: parent.left; anchors.right: parent.right; y: 24
            height: 94
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim
            readonly property real cDate: Math.round(width * 0.3738)
            readonly property real cTide: Math.round(width * 0.5680)
            readonly property real cSize: Math.round(width * 0.6748)
            readonly property real cKind: Math.round(width * 0.7694)
            readonly property real cEnd: Math.round(width * 0.9393)

            Text { anchors.left: parent.left; anchors.leftMargin: 11; y: 8; text: qsTr("Name"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cDate + 9; y: 8; text: qsTr("Date Created"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cTide + 9; y: 8; text: qsTr("Tidemark"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cSize + 9; y: 8; text: qsTr("Size"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cKind + 9; y: 8; text: qsTr("Kind"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

            Repeater {
                model: [tableBox.cDate, tableBox.cTide, tableBox.cSize, tableBox.cKind, tableBox.cEnd]
                delegate: Rectangle {
                    required property real modelData
                    anchors.left: parent.left; anchors.leftMargin: modelData; y: 7
                    width: 1; height: 16
                    color: root.colTick
                }
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; anchors.right: parent.right; anchors.rightMargin: 1; y: 28; height: 1; color: root.hdrSep }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 1; anchors.right: parent.right; anchors.rightMargin: 1; y: 29; height: 0.5; color: root.hdrSubSep }

            ListView {
                anchors.left: parent.left; anchors.leftMargin: 1; anchors.right: parent.right; anchors.rightMargin: 1; y: 30; height: 63; clip: true
                model: root.snapshots
            ScrollKeeper { scopeKey: "snapshots" }
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool sel: root.selectedIndex === index
                    width: ListView.view.width; height: 20
                    color: sel ? Theme.accent.bg : "transparent"
                    Text { anchors.left: parent.left; anchors.leftMargin: 10; width: tableBox.cDate - 16; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.name || ""; textFormat: Text.PlainText; color: sel ? "#ffffff" : root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cDate + 8; width: tableBox.cTide - tableBox.cDate - 14; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.date || ""; textFormat: Text.PlainText; color: sel ? "#ffffff" : root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cTide + 8; width: tableBox.cSize - tableBox.cTide - 14; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.tidemark || ""; textFormat: Text.PlainText; color: sel ? "#ffffff" : root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cSize + 8; width: tableBox.cKind - tableBox.cSize - 14; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.size || ""; textFormat: Text.PlainText; color: sel ? "#ffffff" : root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { anchors.left: parent.left; anchors.leftMargin: tableBox.cKind + 8; width: parent.width - tableBox.cKind - 14; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: modelData.kind || ""; textFormat: Text.PlainText; color: sel ? "#ffffff" : root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }

        // + | - segmented control (0, 126, 64x24, r=7; kept physically LTR)
        Rectangle {
            anchors.left: parent.left; y: 126; width: 64; height: 24; radius: 7
            color: root.btnBg
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 11; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 15.375; y: 7; width: 1.25; height: 10; radius: 0.5; color: root.ink }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 31.5; y: 5; width: 1; height: 14; color: root.segDiv }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 43; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            MouseArea { anchors.left: parent.left; y: 0; width: 32; height: 24; onClicked: root.addSnapshotRequested() }
            MouseArea { anchors.left: parent.left; anchors.leftMargin: 32; y: 0; width: 32; height: 24; onClicked: root.removeSnapshotRequested() }
        }

        // Ellipsis-circle + chevron action menu button (72, 126, 62.5x24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 72; y: 126; width: 62.5; height: 24; radius: 7
            color: actMa.pressed ? root.btnPressed : root.btnBg
            Canvas {
                anchors.fill: parent
                property color s: root.ink
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    if (!c) return;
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

        // Centered status text (y=131.5, 11pt)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 131.5
            text: root.statusText
            textFormat: Text.PlainText
            color: root.titleInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }
    }
}
