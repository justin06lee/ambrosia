import QtQuick
import Ambrosia

// Photos Keyword Manager sheet (501x300 pt, measured offscreen from macOS 27.3
// Photos.app IPXKeywordsManager.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property var keywords: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested()
    signal renameRequested()
    signal shortcutRequested()
    signal accepted()

    implicitWidth: 501
    implicitHeight: 300

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color zebraAlt: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color tableRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrSep: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#323232" : "#e8e8e8"
    readonly property color colTick: dark ? "#444444" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color segDiv: dark ? "#696767" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Keyword table (14, 20, 473x233)
        Rectangle {
            x: 14; y: 20
            width: 473; height: 233
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim
            clip: true

            // Zebra rows (19pt pitch starting at y=29 inside box)
            Item {
                x: 1; y: 29
                width: 471; height: 203
                clip: true
                Repeater {
                    model: 12
                    delegate: Rectangle {
                        required property int index
                        x: 0; y: index * 19
                        width: 471; height: 19
                        color: (index % 2 === 1) ? root.zebraAlt : root.tableBg
                    }
                }

                ListView {
                    anchors.fill: parent
                    model: root.keywords
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: ListView.view.width; height: 19
                        color: index === root.selectedIndex ? (root.dark ? "#2c4a75" : "#0066ff") : "transparent"
                        Text {
                            x: 10; anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name || ""
                            color: index === root.selectedIndex ? "#ffffff" : root.ink
                            font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering
                        }
                        Text {
                            x: 407; anchors.verticalCenter: parent.verticalCenter
                            text: modelData.shortcut || ""
                            color: index === root.selectedIndex ? "#ffffff" : root.ink
                            font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering
                        }
                        MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                    }
                }
            }

            // Header labels
            Text { x: 11; y: 8.5; text: "Keyword"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            Text { x: 408; y: 8.5; text: "Shortcut"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }

            // Column divider tick (x=416 in root => x=402 inside box)
            Rectangle { x: 402; y: 7; width: 1; height: 16; color: root.colTick }

            // Header bottom hairline
            Rectangle { x: 1; y: 28; width: 471; height: 1; color: root.hdrSep }
            Rectangle { x: 1; y: 29; width: 471; height: 0.5; color: root.hdrSubSep }
        }

        // + | - segmented control (14, 265, 64x24, r=7)
        Rectangle {
            x: 14; y: 265; width: 64; height: 24; radius: 7
            color: root.btnBg
            Rectangle { x: 11; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            Rectangle { x: 15.375; y: 7; width: 1.25; height: 10; radius: 0.5; color: root.ink }
            Rectangle { x: 32; y: 5; width: 1; height: 14; color: root.segDiv }
            Rectangle { x: 43; y: 11.5; width: 10; height: 1.25; radius: 0.5; color: root.ink }
            MouseArea { x: 0; y: 0; width: 32; height: 24; onClicked: root.addRequested() }
            MouseArea { x: 32; y: 0; width: 32; height: 24; onClicked: root.removeRequested() }
        }

        Rectangle {
            x: 84; y: 265; width: 73; height: 24; radius: 7
            color: renMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -1; anchors.verticalCenterOffset: 0.5; text: "Rename"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: renMa; anchors.fill: parent; onClicked: root.renameRequested() }
        }

        Rectangle {
            x: 163; y: 265; width: 76.5; height: 24; radius: 7
            color: scMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Shortcut"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: scMa; anchors.fill: parent; onClicked: root.shortcutRequested() }
        }

        Rectangle {
            x: 421; y: 265; width: 66; height: 24; radius: 7
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted() }
        }
    }
}
