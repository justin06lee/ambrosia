import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int selectedLabel: 0

    implicitWidth: 440
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property var labelChips: [
        { name: "Red",    top: "#ff7c84", mid: "#ff525f", bot: "#ff2a3c", rim: "#d94c57" },
        { name: "Orange", top: "#ffce5f", mid: "#ffaf43", bot: "#ff9229", rim: "#d99640" },
        { name: "Yellow", top: "#f9ec68", mid: "#f5de47", bot: "#f2d028", rim: "#d0bd45" },
        { name: "Green",  top: "#bde667", mid: "#a3db44", bot: "#8bd224", rim: "#8dbb41" },
        { name: "Blue",   top: "#89c4e2", mid: "#46a2d2", bot: "#0781c3", rim: "#3d8dba" },
        { name: "Purple", top: "#f09ac9", mid: "#e86ab2", bot: "#e13e9c", rim: "#c65e9a" },
        { name: "Gray",   top: "#bbbbbb", mid: "#9e9e9e", bot: "#848484", rim: "#898989" }
    ]

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Clear label (x) button
    Item {
        x: 24; y: 14; width: 21; height: 20
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = "#686868"
                ctx.lineWidth = 2.0
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(7.3, 6.8); ctx.lineTo(13.7, 13.2)
                ctx.moveTo(13.7, 6.8); ctx.lineTo(7.3, 13.2)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedLabel = 0
        }
    }

    // 7 macOS Finder label chips
    Repeater {
        model: root.labelChips
        Item {
            required property var modelData
            required property int index
            x: 77 + index * 53
            y: 17.5
            width: 21
            height: 15

            // Soft drop shadow
            Rectangle {
                x: 0; y: 1.5; width: 21; height: 13; radius: 3.5
                color: root.dark ? "#1b1a1a" : "#c8c8c8"
            }

            // Glossy chip with subtle tinted border
            Rectangle {
                x: 0; y: 0; width: 21; height: 13; radius: 3.5
                border.width: 0.5
                border.color: modelData.rim
                gradient: Gradient {
                    GradientStop { position: 0.0; color: modelData.top }
                    GradientStop { position: 0.5; color: modelData.mid }
                    GradientStop { position: 1.0; color: modelData.bot }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedLabel = index + 1
            }
        }
    }
}
