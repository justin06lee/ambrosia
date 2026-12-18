// macOS 26 Directory Utility value chooser sheet (choose-win-447x275).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 447
    implicitHeight: 277

    property bool isDark: Theme.dark
    property var values: []
    signal selectAllClicked()
    signal selectNoneClicked()
    signal okClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20
        y: 32
        width: 407
        height: 198
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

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
                height: 15.5
                color: root.isDark ? "#424242" : "#e5e5e5"
            }

            Text {
                x: 33
                y: 6.5
                text: "Value"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }
        }

        // Header divider
        Rectangle {
            x: 1
            y: 28
            width: 405
            height: 1
            color: root.isDark ? "#383838" : "#e5e5e5"
        }

        // Zebra body
        Item {
            x: 1
            y: 29
            width: 405
            height: 168
            clip: true

            Repeater {
                model: 11
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 16
                    width: 405
                    height: 16
                    color: index % 2 === 0
                           ? (root.isDark ? "#1e1e1e" : "#ffffff")
                           : (root.isDark ? "#292929" : "#f4f5f5")

                    Rectangle {
                        visible: index === 0 && root.isDark
                        x: 0
                        y: 0
                        width: 405
                        height: 0.5
                        color: "#2e2e2e"
                    }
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
            y: 238
            width: modelData.bw
            height: 20
            radius: 5
            color: bma.pressed
                   ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
                   : (root.isDark ? "#303030" : "#e3e3e3")

            Text {
                anchors.centerIn: parent
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#dfdfdf" : "#232323"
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
