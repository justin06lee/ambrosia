import QtQuick
import Ambrosia
import Mail

// Mail Message Headers sheet (346x231 pt, measured offscreen from macOS 27.3
// Mail.app RulesPreferences.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property var headers: []

    signal addHeaderRequested()
    signal accepted(var headers)
    signal cancelled()

    implicitWidth: 346
    implicitHeight: 231

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrSep: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#323232" : "#e8e8e8"
    readonly property color colTick: dark ? "#444444" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Table box (20, 20, 306x157)
        Rectangle {
            x: 20; y: 20
            width: 306; height: 157
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim

            // Header label
            Text {
                x: 10; y: 8.5
                text: "Header"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // Column divider tick (x=280, y=27..43 in window => x=260, y=7, h=16 inside box)
            Rectangle {
                x: 260; y: 7
                width: 1; height: 16
                color: root.colTick
            }

            // Header bottom hairline (y=48 in window => y=28 inside box)
            Rectangle {
                x: 1; y: 28
                width: 304; height: 1
                color: root.hdrSep
            }
            Rectangle {
                x: 1; y: 29
                width: 304; height: 0.5
                color: root.hdrSubSep
            }

            ListView {
                x: 1; y: 30
                width: 304; height: 126
                clip: true
                model: root.headers
                delegate: Item {
                    required property string modelData
                    width: ListView.view.width
                    height: 20
                    Text {
                        x: 9
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        color: root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                }
            }
        }

        // "+" button (20, 187, 37.5x24, r=7)
        Rectangle {
            x: 20; y: 187
            width: 37.5; height: 24
            radius: 7
            color: addMa.pressed ? root.btnPressed : root.btnBg

            Rectangle {
                x: 13.75; y: 11.5
                width: 10; height: 1.15
                radius: 0.5
                color: root.ink
            }
            Rectangle {
                x: 18.175; y: 7
                width: 1.15; height: 10
                radius: 0.5
                color: root.ink
            }

            MouseArea {
                id: addMa
                anchors.fill: parent
                onClicked: root.addHeaderRequested()
            }
        }

        // Cancel button (174, 187, 70x24, r=7)
        Rectangle {
            x: 174; y: 187
            width: 70; height: 24
            radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Cancel"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // OK button (256, 187, 70x24, r=7)
        Rectangle {
            x: 256; y: 187
            width: 70; height: 24
            radius: 7
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "OK"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: root.accepted(root.headers)
            }
        }
    }
}
