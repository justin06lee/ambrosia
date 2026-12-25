import QtQuick
import Ambrosia

// Disk Utility RAID Set info table pane (568x186 pt, measured offscreen
// from macOS 27.3 Disk Utility.app SURAIDInfoController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property var members: []
    property bool canDelete: true
    property bool showRepair: false

    signal addMemberRequested()
    signal removeMemberRequested()
    signal repairRequested()
    signal deleteRaidRequested()

    implicitWidth: 568
    implicitHeight: 186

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
    readonly property color disBtnBg: dark ? "#323232" : "#f7f7f7"
    readonly property color disBtnInk: dark ? "#6e6e6e" : "#c3c3c3"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 0; y: 0
            text: "RAID Set"
            color: root.titleInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Table box (0, 24, 568x130)
        Rectangle {
            x: 0; y: 24
            width: 568; height: 130
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim

            // Column headers
            Text { x: 11; y: 8; text: "Name"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { x: 151; y: 8; text: "Size"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { x: 217; y: 8; text: "Type"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { x: 284; y: 8; text: "Media"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { x: 432; y: 8; text: "Status"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

            // Column divider ticks (145, 211, 278, 426)
            Repeater {
                model: [145, 211, 278, 426]
                delegate: Rectangle {
                    required property real modelData
                    x: modelData; y: 7
                    width: 1; height: 16
                    color: root.colTick
                }
            }

            // Header bottom hairline (y=52 in root => y=28 inside box)
            Rectangle { x: 1; y: 28; width: 566; height: 1; color: root.hdrSep }
            Rectangle { x: 1; y: 29; width: 566; height: 0.5; color: root.hdrSubSep }

            ListView {
                x: 1; y: 30; width: 566; height: 99; clip: true
                model: root.members
                delegate: Item {
                    required property var modelData
                    width: ListView.view.width; height: 22
                    Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: modelData.name || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { x: 150; anchors.verticalCenter: parent.verticalCenter; text: modelData.size || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { x: 216; anchors.verticalCenter: parent.verticalCenter; text: modelData.type || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { x: 283; anchors.verticalCenter: parent.verticalCenter; text: modelData.media || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                    Text { x: 431; anchors.verticalCenter: parent.verticalCenter; text: modelData.status || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                }
            }
        }

        // + | - segmented control (0, 162, 64x24, r=7)
        Rectangle {
            x: 0; y: 162; width: 64; height: 24; radius: 7
            color: root.btnBg

            // Plus sign (left half)
            Rectangle { x: 11; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            Rectangle { x: 15.375; y: 7; width: 1.25; height: 10; radius: 0.5; color: root.ink }

            // Center divider
            Rectangle { x: 31.5; y: 5; width: 1; height: 14; color: root.segDiv }

            // Minus sign (right half)
            Rectangle { x: 43; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }

            MouseArea { x: 0; y: 0; width: 32; height: 24; onClicked: root.addMemberRequested() }
            MouseArea { x: 32; y: 0; width: 32; height: 24; onClicked: root.removeMemberRequested() }
        }

        // Repair... button (72, 162, 72x24, r=7)
        Rectangle {
            visible: root.showRepair
            x: 72; y: 162; width: 72; height: 24; radius: 7
            color: repMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: "Repair..."
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: repMa; anchors.fill: parent; onClicked: root.repairRequested() }
        }

        // Delete RAID... button (461.5, 162, 106.5x24, r=7)
        Rectangle {
            x: 461.5; y: 162; width: 106.5; height: 24; radius: 7
            color: root.canDelete ? (delMa.pressed ? root.btnPressed : root.btnBg) : root.disBtnBg
            Text {
                anchors.centerIn: parent
                text: "Delete RAID..."
                color: root.canDelete ? root.ink : root.disBtnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: delMa; anchors.fill: parent; enabled: root.canDelete; onClicked: root.deleteRaidRequested() }
        }
    }
}
