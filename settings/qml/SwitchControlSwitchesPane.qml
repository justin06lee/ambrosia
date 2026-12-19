// macOS 26 Accessibility Switch Control Switches tab pane (SwitchControl-Switches_t0i2-412x331).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 412
    implicitHeight: 331

    property bool isDark: Theme.dark
    property var switchesModel: []
    property int selectedIndex: -1
    property bool autoScanning: true
    property bool canToggleAutoScan: false

    signal addSwitchRequested()
    signal removeSwitchRequested(int index)
    signal moreActionsRequested()
    signal autoScanToggled(bool enabled)
    signal timingRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        x: 17
        y: 12
        width: 378
        height: 144
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.switchesModel
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 24
                color: root.selectedIndex === index ? Theme.accent : "transparent"

                Text {
                    x: 10
                    width: parent.width - 20
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.name || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#fbfbfb" : "#000000")
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // 3-segment pill: + | - | (...)
    Rectangle {
        x: 17
        y: 164
        width: 69
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Rectangle { x: 23; y: 4; width: 1; height: 16; color: root.isDark ? "#717171" : "#c1c1c1" }
        Rectangle { x: 46; y: 4; width: 1; height: 16; color: root.isDark ? "#717171" : "#c1c1c1" }

        Canvas {
            id: swSegGlyphs
            anchors.fill: parent
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var fg = dk ? "#e4e4e4" : "#303030"
                ctx.strokeStyle = fg
                ctx.fillStyle = fg
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                // +
                ctx.beginPath()
                ctx.moveTo(11.5, 7.0); ctx.lineTo(11.5, 17.0)
                ctx.moveTo(6.5, 12.0); ctx.lineTo(16.5, 12.0)
                ctx.stroke()
                // -
                ctx.beginPath()
                ctx.moveTo(29.5, 12.0); ctx.lineTo(39.5, 12.0)
                ctx.stroke()
                // (...) circle + 3 dots
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.arc(57.5, 12.0, 6.0, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath(); ctx.arc(54.5, 12.0, 1.0, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath(); ctx.arc(57.5, 12.0, 1.0, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath(); ctx.arc(60.5, 12.0, 1.0, 0, Math.PI * 2); ctx.fill()
            }
        }

        MouseArea { x: 0; y: 0; width: 23; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.addSwitchRequested() }
        MouseArea { x: 23; y: 0; width: 23; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.removeSwitchRequested(root.selectedIndex) }
        MouseArea { x: 46; y: 0; width: 23; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.moreActionsRequested() }
    }

    Text {
        x: 17
        y: 271.5
        text: "To turn off auto scan, add the 'Move to Next Item' action first."
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    Item {
        x: 17
        y: 290.5
        width: 140
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.canToggleAutoScan
                   ? (root.autoScanning ? (root.isDark ? "#484848" : "#e2e2e2") : (root.isDark ? "#3d3d3d" : "#ebebeb"))
                   : (root.autoScanning ? (root.isDark ? "#353535" : "#f0f0f0") : (root.isDark ? "#2f2f2f" : "#f5f5f5"))

            Canvas {
                id: autoTick
                anchors.fill: parent
                visible: root.autoScanning
                property bool dk: root.isDark
                property bool act: root.canToggleAutoScan
                onDkChanged: requestPaint()
                onActChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = act
                        ? (dk ? "#efefef" : "#222222")
                        : (dk ? "#888888" : "#b4b4b4")
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: "Auto scanning"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canToggleAutoScan
                   ? (root.isDark ? "#fbfbfb" : "#000000")
                   : (root.isDark ? "#636363" : "#c9c9c9")
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.canToggleAutoScan
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.autoScanning = !root.autoScanning
                root.autoScanToggled(root.autoScanning)
            }
        }
    }

    Rectangle {
        x: 316.5
        y: 287
        width: 75.5
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Timing..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.timingRequested()
        }
    }
}
