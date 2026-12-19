// macOS 26 ImageKit Filter Browser (Small size) pane — pixel-matched to
// Quartz FilterBrowserIKUISizeSmall-view-526x389 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 526
    implicitHeight: 389
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string searchText: ""
    property bool previewEnabled: true

    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    onDkChanged: {
        searchIconCanvas.requestPaint()
        pmCanvas.requestPaint()
        chkCanvas.requestPaint()
    }
    onPreviewEnabledChanged: chkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Search field (337x22 at x=19, y=18.5)
    Rectangle {
        x: 19
        y: 18.5
        width: 337
        height: 22
        radius: 11
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        Canvas {
            id: searchIconCanvas
            x: 5.5
            y: 4.5
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#9e9e9e" : "#767676"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.6, 5.6, 3.6, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.3, 8.3)
                ctx.lineTo(11.1, 11.1)
                ctx.stroke()
            }
        }

        TextInput {
            id: searchInput
            x: 19
            y: 3.5
            width: parent.width - 28
            height: 15
            text: root.searchText
            onTextChanged: root.searchText = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
            clip: true

            Text {
                visible: searchInput.text.length === 0
                text: "Search"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dk ? "#9e9e9e" : "#767676"
                renderType: Text.QtRendering
            }
        }
    }

    // Split filter list area (335x294 at x=20, y=47; divider at global x=187 -> local x=167)
    Rectangle {
        x: 20
        y: 47
        width: 335
        height: 294
        color: root.dk ? "#1e1e1e" : "#ffffff"

        Rectangle {
            x: 167
            y: 0
            width: 1
            height: parent.height
            color: root.dk ? "#393939" : "#e5e5e5"
        }
    }

    // + / - square button bar (44x20 at x=20, y=349)
    Item {
        x: 20
        y: 349
        width: 44
        height: 20

        Canvas {
            id: pmCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var grad = ctx.createLinearGradient(0, 1, 0, 19)
                grad.addColorStop(0.0, root.dk ? "#404040" : "#fafafa")
                grad.addColorStop(1.0, root.dk ? "#393939" : "#f5f5f5")
                var bd = root.dk ? "#565656" : "#b4b4b4"
                var glyph = root.dk ? "#fafafa" : "#1c1c1c"
                ctx.fillStyle = grad
                ctx.fillRect(1, 1, 20, 18)
                ctx.fillRect(23, 1, 20, 18)
                ctx.fillStyle = bd
                ctx.fillRect(0, 0, 44, 1)
                ctx.fillRect(0, 19, 44, 1)
                ctx.fillRect(0, 0, 1, 20)
                ctx.fillRect(21, 0, 2, 20)
                ctx.fillRect(43, 0, 1, 20)
                ctx.fillStyle = glyph
                ctx.fillRect(7, 9.5, 8, 1)
                ctx.fillRect(10.5, 6, 1, 8)
                ctx.fillRect(29, 9.5, 8, 1)
            }
        }

        MouseArea { x: 0; y: 0; width: 22; height: 20; onClicked: root.addClicked() }
        MouseArea { x: 22; y: 0; width: 22; height: 20; onClicked: root.removeClicked() }
    }

    // Small Preview checkbox (14x14 at x=72, y=352)
    Item {
        x: 72
        y: 352
        width: 66
        height: 14

        Canvas {
            id: chkCanvas
            x: 0
            y: 0
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = root.dk ? "#3e3e3e" : "#d4d4d4"
                ctx.beginPath()
                ctx.roundedRect(0, 0, 14, 14, 3.5, 3.5)
                ctx.fill()
                if (root.previewEnabled) {
                    ctx.strokeStyle = root.dk ? "#f2f2f2" : "#1c1c1c"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(6.0, 10.1)
                    ctx.lineTo(10.6, 4.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18.5
            y: 0.5
            text: "Preview"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.previewEnabled = !root.previewEnabled
        }
    }

    // Cancel small button (56x20 at x=386, y=349)
    Rectangle {
        x: 386
        y: 349
        width: 56
        height: 20
        radius: 5
        color: cancelMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // OK small button (56x20 at x=450, y=349)
    Rectangle {
        x: 450
        y: 349
        width: 56
        height: 20
        radius: 5
        color: okMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
