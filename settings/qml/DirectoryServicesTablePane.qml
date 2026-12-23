// macOS 27.3 Directory Utility Services tab pane (MainWindow-Services_t1i0-777x485).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 777
    implicitHeight: 485

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property var services: []
    property int selectedIndex: -1

    signal serviceToggled(int index, bool enabled)
    signal editServiceRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20
        y: 20
        width: 737
        height: 426
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "Enable"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dark ? "#ffffff" : "#2c2c2c"
                renderType: Text.QtRendering
            }
            Rectangle { x: 55; y: 6; width: 1; height: 16; radius: 0.5; color: root.dark ? "#444444" : "#e5e5e5" }

            Text {
                x: 61
                anchors.verticalCenter: parent.verticalCenter
                text: "Service"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dark ? "#ffffff" : "#2c2c2c"
                renderType: Text.QtRendering
            }
            Rectangle { x: 336; y: 6; width: 1; height: 16; radius: 0.5; color: root.dark ? "#444444" : "#e5e5e5" }

            Text {
                x: 342
                anchors.verticalCenter: parent.verticalCenter
                text: "Version"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.dark ? "#ffffff" : "#2c2c2c"
                renderType: Text.QtRendering
            }
            Rectangle { x: 705; y: 6; width: 1; height: 16; radius: 0.5; color: root.dark ? "#444444" : "#e5e5e5" }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dark ? "#3d3d3d" : "#e5e5e5"
        }

        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }

        Item {
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true

            Repeater {
                model: 20
                Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : (19.5 + (index - 1) * 20)
                    width: parent.width
                    height: index === 0 ? 19.5 : 20
                    color: (index % 2 === 0)
                           ? (root.dark ? "#1e1e1e" : "#ffffff")
                           : (root.dark ? "#2c2c2c" : "#f4f5f5")
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.services
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 20
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                    Text {
                        x: 61; width: 270; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.service || ""
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dark ? "#fbfbfb" : "#050505")
                        renderType: Text.QtRendering
                    }
                    Text {
                        x: 342; width: 355; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.version || ""
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dark ? "#fbfbfb" : "#050505")
                        renderType: Text.QtRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Small square edit pencil button (23x20) painted via Canvas (alpha=255)
    Canvas {
        id: editBtnCanvas
        x: 20
        y: 453
        width: 23
        height: 20
        property bool dk: root.dark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            if (dk) {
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
            ctx.strokeStyle = dk ? "#5b5959" : "#b4b4b4"
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            // Pencil icon
            ctx.strokeStyle = dk ? "#e3e2e2" : "#2a2a2a"
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(7.5, 14.5); ctx.lineTo(15.0, 7.0)
            ctx.stroke()
            ctx.fillStyle = dk ? "#e3e2e2" : "#2a2a2a"
            ctx.beginPath()
            ctx.moveTo(6.5, 15.5); ctx.lineTo(8.5, 14.8); ctx.lineTo(7.2, 13.5)
            ctx.closePath(); ctx.fill()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.editServiceRequested(root.selectedIndex)
        }
    }
}
