// macOS 26 Directory Utility Services tab pane — pixel-matched to
// MainWindow-Main_t0i0-809x549 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 809
    implicitHeight: 549
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var services: []
    property int selectedIndex: -1

    signal editRequested(int index)
    signal helpRequested()
    signal applyRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        id: tableFrame
        x: 36
        y: 23
        width: 737
        height: 426
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"
        clip: true

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27
            z: 2

            Repeater {
                model: [55, 336, 705]
                delegate: Rectangle {
                    required property real modelData
                    x: modelData
                    y: 6
                    width: 1
                    height: 16
                    color: root.dk ? "#414141" : "#e5e5e5"
                }
            }

            Text {
                x: 10.5
                y: 8.5
                text: "Enable"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#272727"
                renderType: Text.QtRendering
            }

            Text {
                x: 61.5
                y: 8.5
                text: "Service"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#272727"
                renderType: Text.QtRendering
            }

            Text {
                x: 342.5
                y: 8.5
                text: "Version"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#272727"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            z: 2
            color: root.dk ? "#393939" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            z: 2
            color: root.dk ? "#343434" : "#eaeaea"
        }

        Item {
            id: tableBody
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 20
                delegate: Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : 19.5 + (index - 1) * 20
                    width: tableBody.width
                    height: index === 0 ? 19.5 : 20
                    color: (root.selectedIndex === index && index < root.services.length)
                        ? Theme.accent
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#2d2d2d" : "#f4f5f5"))

                    Row {
                        visible: index < root.services.length
                        anchors.fill: parent

                        Item { width: 61.5; height: parent.height }
                        Text {
                            width: 276
                            anchors.verticalCenter: parent.verticalCenter
                            text: index < root.services.length ? (root.services[index].name || "") : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                            elide: Text.ElideRight
                            renderType: Text.QtRendering
                        }
                        Item { width: 5; height: parent.height }
                        Text {
                            width: 350
                            anchors.verticalCenter: parent.verticalCenter
                            text: index < root.services.length ? (root.services[index].version || "") : ""
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                            elide: Text.ElideRight
                            renderType: Text.QtRendering
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (index < root.services.length)
                                root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // Small square edit pencil button
    Canvas {
        id: editBtnCanvas
        x: 36
        y: 456
        width: 23
        height: 20
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var g = ctx.createLinearGradient(0, 0, 0, height)
            if (root.dk) {
                g.addColorStop(0.0, "#4b4b4b")
                g.addColorStop(1.0, "#414141")
            } else {
                g.addColorStop(0.0, "#fafafa")
                g.addColorStop(1.0, "#f5f5f5")
            }
            ctx.fillStyle = g
            ctx.fillRect(0.5, 0.5, width - 1, height - 1)
            ctx.strokeStyle = root.dk ? "#646464" : "#b4b4b4"
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            // Pencil icon
            ctx.strokeStyle = root.dk ? "#e0e0e0" : "#303030"
            ctx.lineWidth = 1.35
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(7.0, 14.2)
            ctx.lineTo(15.2, 6.0)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(6.2, 15.0)
            ctx.lineTo(7.4, 13.8)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDkChanged() { editBtnCanvas.requestPaint() }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.editRequested(root.selectedIndex)
        }
    }

    // Help circle button
    Rectangle {
        x: 678
        y: 505
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed
            ? (root.dk ? "#444444" : "#e0e0e0")
            : (root.dk ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Apply button
    Rectangle {
        x: 714
        y: 505
        width: 59
        height: 24
        radius: 6
        color: applyMa.pressed
            ? (root.dk ? "#444444" : "#e0e0e0")
            : (root.dk ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Apply"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: applyMa
            anchors.fill: parent
            onClicked: root.applyRequested()
        }
    }
}
