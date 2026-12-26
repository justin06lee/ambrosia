import QtQuick
import Ambrosia

// Mail Rule custom header list sheet, pixel-matched to macOS 27.3 Mail's
// RulesPreferences.nib Header panel (346×231 pt).
Rectangle {
    id: root

    implicitWidth: 346
    implicitHeight: 231
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var headers: []

    signal addHeaderClicked()
    signal cancelled()
    signal accepted()

    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#323232" : "#e8e8e8"
    readonly property color colDivider: dark ? "#444444" : "#e5e5e5"
    readonly property color headerInk: dark ? "#e3e3e3" : "#343434"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    // Header table (x=20, y=20, w=306, h=157)
    Rectangle {
        x: 20; y: 20; width: 306; height: 157
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 304; height: 27

            Text {
                x: 10; y: 6.5; width: 240; height: 15
                text: "Header"
                color: root.headerInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                x: 259; y: 6; width: 1; height: 16
                color: root.colDivider
            }
        }

        Rectangle { x: 1; y: 28; width: 304; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 304; height: 0.5; color: root.headerShadow }

        ListView {
            x: 1; y: 30; width: 304; height: 126
            clip: true
            model: root.headers
            delegate: Item {
                width: 304; height: 22
                Text {
                    x: 10; y: 3; width: 284; height: 16
                    text: modelData || ""
                    color: root.bodyInk
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    // Plus button (x=20, y=187, w=37.5, h=24, r=7)
    Rectangle {
        x: 20; y: 187; width: 37.5; height: 24; radius: 7
        color: root.btnFill

        Rectangle { anchors.centerIn: parent; width: 10; height: 1.15; radius: 0.55; color: root.btnInk }
        Rectangle { anchors.centerIn: parent; width: 1.15; height: 10; radius: 0.55; color: root.btnInk }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addHeaderClicked()
        }
    }

    // Cancel button (x=174, y=187, w=70, h=24, r=7)
    Rectangle {
        x: 174; y: 187; width: 70; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // OK button (x=256, y=187, w=70, h=24, r=7)
    Rectangle {
        x: 256; y: 187; width: 70; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
