// macOS 27.3 Terminal Settings Window Groups tab pane (TTAppPreferences-WindowGroups_t0i2-667x511).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 667
    implicitHeight: 511

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var windowGroups: []
    property int selectedIndex: -1

    signal removeGroupRequested(int index)
    signal actionsMenuRequested()
    signal helpRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 21
        width: 627
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "A window group is a configuration of one or more Terminal windows. Use the \u201CSave Windows as\nGroup...\u201D item in the Window menu to save a new one."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 60
        width: 627
        height: 396
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 21
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 19
                    width: parent.width
                    height: 19
                    color: (index % 2 === 0)
                           ? (root.isDark ? "#1e1e1e" : "#ffffff")
                           : (root.isDark ? "#2d2d2d" : "#f4f5f5")
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.windowGroups
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 19
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                    Text {
                        x: 10; width: parent.width - 20; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData
                        font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                        color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#fbfbfb" : "#000000")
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

    // Small square - | (...)v button (57x20) painted via Canvas (alpha=255)
    Canvas {
        id: grpBarCanvas
        x: 20
        y: 465
        width: 57
        height: 20
        property bool dk: root.isDark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 1, 0, height - 1)
            if (dk) {
                g.addColorStop(0.0, "#454343")
                g.addColorStop(0.72, "#3f3e3e")
                g.addColorStop(1.0, "#3f3d3d")
            } else {
                g.addColorStop(0.0, "#fafafa")
                g.addColorStop(1.0, "#f5f5f5")
            }
            ctx.fillStyle = g
            ctx.fillRect(1, 1, width - 2, height - 2)
            ctx.strokeStyle = dk ? "#5b5959" : "#b4b4b4"
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            // Divider at x=21..22
            ctx.fillStyle = dk ? "#848383" : "#b4b4b4"
            ctx.fillRect(21, 1, 1, height - 2)
            var fg = dk ? "#e1e1e1" : "#242424"
            ctx.strokeStyle = fg
            ctx.fillStyle = fg
            // -
            ctx.lineWidth = 1.25
            ctx.beginPath()
            ctx.moveTo(6.5, 10.0); ctx.lineTo(15.5, 10.0)
            ctx.stroke()
            // (...) circle + 3 dots
            ctx.lineWidth = 1.2
            ctx.beginPath()
            ctx.arc(33.5, 10.0, 6.0, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath(); ctx.arc(30.5, 10.0, 0.9, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath(); ctx.arc(33.5, 10.0, 0.9, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath(); ctx.arc(36.5, 10.0, 0.9, 0, Math.PI * 2); ctx.fill()
            // down chevron
            ctx.lineWidth = 1.2
            ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(46.0, 8.5); ctx.lineTo(49.0, 11.5); ctx.lineTo(52.0, 8.5)
            ctx.stroke()
        }

        MouseArea { x: 0; y: 0; width: 21; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: root.removeGroupRequested(root.selectedIndex) }
        MouseArea { x: 22; y: 0; width: 35; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: root.actionsMenuRequested() }
    }

    Rectangle {
        x: 623
        y: 467
        width: 24
        height: 24
        radius: 12
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }
}
