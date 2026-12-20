// macOS 27.3 ImageKit Filter Browser (Small size) pane — pixel-matched to
// ImageKit FilterBrowserIKUISizeSmall.nib (526x390) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 526
    implicitHeight: 390
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string searchText: ""
    property bool previewEnabled: true

    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    onDarkChanged: {
        searchIconCanvas.requestPaint()
        pmCanvas.requestPaint()
        chkCanvas.requestPaint()
    }
    onPreviewEnabledChanged: chkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Search field (337x22 at x=19, y=19)
    Rectangle {
        x: 19
        y: 19
        width: 337
        height: 22
        radius: 11
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        Canvas {
            id: searchIconCanvas
            x: 5.5
            y: 4.5
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#adadad" : "#878787"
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
            color: root.dark ? "#e5e5e5" : "#2c2c2c"
            renderType: Text.QtRendering
            clip: true

            Text {
                visible: searchInput.text.length === 0
                text: "Search"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dark ? "#adadad" : "#878787"
                renderType: Text.QtRendering
            }
        }
    }

    // Filter list area (335x294 at x=20, y=48)
    Rectangle {
        x: 20
        y: 48
        width: 335
        height: 294
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // + / - square button bar (44x20 at x=20, y=350)
    Item {
        x: 20
        y: 350
        width: 44
        height: 20

        Canvas {
            id: pmCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var rows = root.dark ? [
                    [1.0, 2.0, "#4e4d4d"], [3.0, 3.0, "#4d4c4c"], [6.0, 1.5, "#4c4b4b"],
                    [7.5, 2.5, "#4b4949"], [10.0, 2.0, "#494949"], [12.0, 1.5, "#494848"],
                    [13.5, 2.5, "#484747"], [16.0, 3.0, "#474646"]
                ] : [
                    [1.0, 6.0, "#f9f9f9"], [7.0, 3.0, "#f8f8f8"],
                    [10.0, 3.0, "#f7f7f7"], [13.0, 3.5, "#f6f6f6"], [16.5, 2.5, "#f5f5f5"]
                ]
                for (var i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i][2]
                    ctx.fillRect(1, rows[i][0], 42, rows[i][1])
                }
                ctx.fillStyle = root.dark ? "#676666" : "#b4b4b4"
                ctx.fillRect(0, 0, 44, 1)
                ctx.fillRect(0, 19, 44, 1)
                ctx.fillRect(0, 0, 1, 20)
                ctx.fillRect(21, 0, 2, 20)
                ctx.fillRect(43, 0, 1, 20)
                ctx.fillStyle = root.dark ? "#e5e5e5" : "#2c2c2c"
                ctx.fillRect(7, 9.5, 8, 1)
                ctx.fillRect(10.5, 6, 1, 8)
                ctx.fillStyle = root.dark ? "#b9b9b9" : "#595959"
                ctx.fillRect(29, 9.5, 8, 1)
            }
        }

        MouseArea { x: 0; y: 0; width: 22; height: 20; onClicked: root.addClicked() }
        MouseArea { x: 22; y: 0; width: 22; height: 20; onClicked: root.removeClicked() }
    }

    // Small Preview checkbox (14x14 at x=72, y=353)
    Item {
        x: 72
        y: 353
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
                ctx.fillStyle = root.previewEnabled
                    ? (root.dark ? "#4c4b4b" : "#e2e2e2")
                    : (root.dark ? "#403f3f" : "#ebebeb")
                ctx.beginPath()
                ctx.roundedRect(0, 0, 14, 14, 3.5, 3.5)
                ctx.fill()
                if (root.previewEnabled) {
                    ctx.strokeStyle = root.dark ? "#e7e7e7" : "#2c2c2c"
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
            color: root.dark ? "#e5e5e5" : "#2c2c2c"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.previewEnabled = !root.previewEnabled
        }
    }

    // Cancel small button (56x20 at x=386, y=350)
    Rectangle {
        x: 386
        y: 350
        width: 56
        height: 20
        radius: 5
        color: cancelMa.pressed
            ? (root.dark ? "#454444" : "#e2e2e2")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // OK small button (56x20 at x=450, y=350)
    Rectangle {
        x: 450
        y: 350
        width: 56
        height: 20
        radius: 5
        color: okMa.pressed
            ? (root.dark ? "#454444" : "#e2e2e2")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
