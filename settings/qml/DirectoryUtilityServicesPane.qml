// macOS 27.3 Directory Utility Services tab pane — pixel-matched to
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

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property var services: []
    property int selectedIndex: -1

    signal editRequested(int index)
    signal helpRequested()
    signal applyRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        id: tableFrame
        x: 36
        y: 23
        width: 737
        height: 426
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e8e8e8"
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
                    color: root.dk ? "#444444" : "#e5e5e5"
                }
            }

            Text {
                x: 10.5
                y: 8.5
                text: "Enable"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#2c2c2c"
                renderType: Text.QtRendering
            }

            Text {
                x: 61.5
                y: 8.5
                text: "Service"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#2c2c2c"
                renderType: Text.QtRendering
            }

            Text {
                x: 342.5
                y: 8.5
                text: "Version"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dk ? "#ffffff" : "#2c2c2c"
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
            color: root.dk ? "#323232" : "#e8e8e8"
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
                        ? Theme.accent.bg
                        : ((index % 2 === 0)
                            ? (root.dk ? "#1e1e1e" : "#ffffff")
                            : (root.dk ? "#2c2c2c" : "#f4f5f5"))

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
        property bool dkFlag: root.dk
        onDkFlagChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            if (dkFlag) {
                ctx.fillStyle = "#454343"; ctx.fillRect(1, 1, width - 2, 2)
                ctx.fillStyle = "#444242"; ctx.fillRect(1, 3, width - 2, 3)
                ctx.fillStyle = "#434141"; ctx.fillRect(1, 6, width - 2, 1.5)
                ctx.fillStyle = "#424040"; ctx.fillRect(1, 7.5, width - 2, 2.5)
                ctx.fillStyle = "#413f3f"; ctx.fillRect(1, 10, width - 2, 2)
                ctx.fillStyle = "#403f3f"; ctx.fillRect(1, 12, width - 2, 1.5)
                ctx.fillStyle = "#3f3e3e"; ctx.fillRect(1, 13.5, width - 2, 2.5)
                ctx.fillStyle = "#3f3d3d"; ctx.fillRect(1, 16, width - 2, 3)
            } else {
                ctx.fillStyle = "#fafafa"; ctx.fillRect(1, 1, width - 2, 2.5)
                ctx.fillStyle = "#f9f9f9"; ctx.fillRect(1, 3.5, width - 2, 3.5)
                ctx.fillStyle = "#f8f8f8"; ctx.fillRect(1, 7, width - 2, 3)
                ctx.fillStyle = "#f7f7f7"; ctx.fillRect(1, 10, width - 2, 3)
                ctx.fillStyle = "#f6f6f6"; ctx.fillRect(1, 13, width - 2, 3.5)
                ctx.fillStyle = "#f5f5f5"; ctx.fillRect(1, 16.5, width - 2, 2.5)
            }
            ctx.strokeStyle = dkFlag ? "#5b5959" : "#b4b4b4"
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            // Pencil icon
            ctx.strokeStyle = dkFlag ? "#e3e2e2" : "#2a2a2a"
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(7.5, 14.5)
            ctx.lineTo(15.0, 7.0)
            ctx.stroke()
            ctx.fillStyle = dkFlag ? "#e3e2e2" : "#2a2a2a"
            ctx.beginPath()
            ctx.moveTo(6.5, 15.5); ctx.lineTo(8.5, 14.8); ctx.lineTo(7.2, 13.5)
            ctx.closePath(); ctx.fill()
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.editRequested(root.selectedIndex)
        }
    }

    Text {
        x: 69
        y: 509
        text: "Click the lock to make changes."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    // Help circle button
    Rectangle {
        x: 678
        y: 505
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed
            ? (root.dk ? "#444242" : "#dadada")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.dk ? "#e0e0e0" : "#242424"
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
        radius: 7
        color: applyMa.pressed
            ? (root.dk ? "#444242" : "#dadada")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Apply"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: applyMa
            anchors.fill: parent
            onClicked: root.applyRequested()
        }
    }
}
