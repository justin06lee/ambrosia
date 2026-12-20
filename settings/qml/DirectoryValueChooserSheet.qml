// macOS 27.3 Directory Utility value chooser sheet (choose-win-447x275).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 447
    implicitHeight: 275

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property var values: []
    signal selectAllClicked()
    signal selectNoneClicked()
    signal okClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20
        y: 30
        width: 407
        height: 198
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        // Header
        Item {
            x: 1
            y: 1
            width: 405
            height: 27

            Rectangle {
                x: 27
                y: 6
                width: 1
                height: 16
                color: root.dark ? "#414141" : "#e5e5e5"
            }

            Rectangle {
                x: 387
                y: 6
                width: 1
                height: 16
                color: root.dark ? "#414141" : "#e5e5e5"
            }

            Rectangle {
                x: 404
                y: 6
                width: 1
                height: 16
                color: root.dark ? "#484848" : "#e5e5e5"
            }

            Text {
                x: 33
                y: 6.5
                text: "Value"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.dark ? "#ffffff" : "#262626"
                renderType: Text.QtRendering
            }
        }

        // Header divider
        Rectangle {
            x: 1
            y: 28
            width: 405
            height: 1
            color: root.dark ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            x: 1
            y: 29
            width: 405
            height: 0.5
            color: root.dark ? "#343434" : "#eaeaea"
        }

        // Zebra body (stops 17pt before right border for NSScrollView scroller gutter)
        Item {
            x: 1
            y: 29.5
            width: 405
            height: 167.5
            clip: true

            Repeater {
                model: 11
                Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : (15.5 + (index - 1) * 16)
                    width: 388
                    height: index === 0 ? 15.5 : 16
                    color: index % 2 === 0
                           ? (root.dark ? "#1e1e1e" : "#ffffff")
                           : (root.dark ? "#2d2d2d" : "#f4f5f5")
                }
            }
        }
    }

    Repeater {
        model: [
            { bx: 20,  bw: 86,  label: "Select All",  kind: 0 },
            { bx: 114, bw: 102, label: "Select None", kind: 1 },
            { bx: 357, bw: 70,  label: "OK",          kind: 2 }
        ]

        Rectangle {
            required property var modelData
            x: modelData.bx
            y: 236
            width: modelData.bw
            height: 20
            radius: 5
            color: bma.pressed
                   ? (root.dark ? "#4c4b4b" : "#dcdcdc")
                   : (root.dark ? "#3b3a3a" : "#efefef")

            Text {
                anchors.centerIn: parent
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.dark ? "#e5e5e5" : "#303030"
                renderType: Text.QtRendering
            }

            MouseArea {
                id: bma
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (modelData.kind === 0) root.selectAllClicked()
                    else if (modelData.kind === 1) root.selectNoneClicked()
                    else root.okClicked()
                }
            }
        }
    }
}
