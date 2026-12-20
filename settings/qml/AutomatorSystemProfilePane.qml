// macOS 27.3 Golden Gate Automator System Profile export pane — pixel-matched to
// SystemProfile main-view-328x220 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 328
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var exportFormats: ["Text", "XML"]
    property int formatIndex: 0
    property var categories: []
    property int selectedIndex: -1

    signal formatSelected(int index, string format)
    signal selectAllRequested()
    signal deselectAllRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 13
        text: "Export Format:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 96
        y: 10
        width: 79
        height: 20
        radius: 5
        color: fmtMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.exportFormats[root.formatIndex] || "Text"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        Canvas {
            id: fmtChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1)
                ctx.lineTo(5.0, 1.3)
                ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9)
                ctx.lineTo(5.0, 9.7)
                ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { fmtChev.requestPaint() }
            }
        }

        MouseArea {
            id: fmtMa
            anchors.fill: parent
            onClicked: {
                root.formatIndex = (root.formatIndex + 1) % root.exportFormats.length
                root.formatSelected(root.formatIndex, root.exportFormats[root.formatIndex])
            }
        }
    }

    // Categories zebra table
    Rectangle {
        id: tableFrame
        x: 10
        y: 37
        width: 308
        height: 146
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e9e9e9"
        clip: true

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            z: 2

            Rectangle {
                x: 23
                y: 6
                width: 1
                height: 16
                color: root.dk ? "#454545" : "#e5e5e5"
            }

            Rectangle {
                visible: !root.dk
                x: 305
                y: 6
                width: 1
                height: 16
                color: "#e9e9e9"
            }

            Text {
                x: 29.5
                y: 8.5
                text: "Categories"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#e5e5e5" : "#262626"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dk ? "#3d3d3d" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: root.dk ? "#323232" : "#e9e9e9"
        }

        Item {
            id: tableBody
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 8
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : 15.5 + (index - 1) * 16
                    width: root.dk ? tableBody.width : 293
                    height: index === 0 ? 15.5 : 16
                    color: (root.selectedIndex === index && index < root.categories.length)
                        ? Theme.accent
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#2c2c2c" : "#f4f5f5"))

                    Text {
                        visible: index < root.categories.length
                        x: 29.5
                        width: parent.width - 34
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.categories.length ? String(root.categories[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                        elide: Text.ElideRight
                        renderType: Text.QtRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.categories.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        x: 10
        y: 191
        width: 86
        height: 20
        radius: 5
        color: selMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Select All"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: selMa
            anchors.fill: parent
            onClicked: root.selectAllRequested()
        }
    }

    Rectangle {
        x: 104
        y: 191
        width: 86
        height: 20
        radius: 5
        color: desMa.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Deselect All"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: desMa
            anchors.fill: parent
            onClicked: root.deselectAllRequested()
        }
    }
}
