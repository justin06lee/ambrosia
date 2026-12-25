// macOS 27.3 Directory Utility Search Policy tab pane (MainWindow-Authentication_t1i1-777x485).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 777
    implicitHeight: 485

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property var searchPaths: ["Automatic", "Local directory", "Custom path"]
    property int searchPathIndex: 0
    property var domains: []
    property int selectedIndex: -1

    signal searchPathChanged(int index)
    signal addDomainRequested()
    signal removeDomainRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 240
        y: 13
        width: 98.5
        horizontalAlignment: Text.AlignRight
        text: "Search Path:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 346.5
        y: 9
        width: 170
        height: 24
        radius: 7
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.searchPaths[root.searchPathIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: spChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.searchPathIndex = (root.searchPathIndex + 1) % root.searchPaths.length
                root.searchPathChanged(root.searchPathIndex)
            }
        }
    }

    Rectangle {
        x: 20
        y: 40
        width: 737
        height: 405
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "Directory Domains"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                font.weight: Font.Medium
                color: root.dark ? "#ffffff" : "#2c2c2c"
                renderType: Text.NativeRendering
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
                model: 22
                Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : (17.5 + (index - 1) * 18)
                    width: parent.width
                    height: index === 0 ? 17.5 : 18
                    color: (index % 2 === 0)
                           ? (root.dark ? "#1e1e1e" : "#ffffff")
                           : (root.dark ? "#2d2d2d" : "#f4f5f5")
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.domains
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 18
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                    Text {
                        x: 10; width: parent.width - 20; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData
                        font.family: Theme.uiFont; font.pixelSize: 11
                        color: root.selectedIndex === index ? "#ffffff" : (root.dark ? "#fbfbfb" : "#050505")
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Small square + | - segmented control (45x20) painted via Canvas (alpha=255)
    Canvas {
        id: addRemCanvas
        x: 20
        y: 453
        width: 45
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
            // Center vertical divider at x=22..23
            ctx.fillStyle = dk ? "#848383" : "#b4b4b4"
            ctx.fillRect(22, 1, 1, height - 2)
            // +
            ctx.strokeStyle = dk ? "#e3e2e2" : "#2a2a2a"
            ctx.lineWidth = 1.25
            ctx.beginPath()
            ctx.moveTo(11.5, 5.5); ctx.lineTo(11.5, 14.5)
            ctx.moveTo(7.0, 10.0); ctx.lineTo(16.0, 10.0)
            ctx.stroke()
            // -
            ctx.beginPath()
            ctx.moveTo(29.0, 10.0); ctx.lineTo(38.0, 10.0)
            ctx.stroke()
        }

        MouseArea { x: 0; y: 0; width: 22; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: root.addDomainRequested() }
        MouseArea { x: 23; y: 0; width: 22; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: root.removeDomainRequested(root.selectedIndex) }
    }

    Text {
        x: 73
        y: 456.5
        text: "Drag directory domains into the order you prefer."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.DemiBold
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
