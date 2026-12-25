// macOS 27.3 ImageKit Filter Browser pane — pixel-matched to
// FilterBrowserIKUISizeMini.nib (497x327) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 497
    implicitHeight: 327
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

    // Search field
    Rectangle {
        x: 19
        y: 19
        width: 273
        height: 18
        radius: 9
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: searchIconCanvas
            x: 4.5
            y: 3
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#a6a5a5" : "#828282"
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.2, 5.2, 3.3, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(7.7, 7.7)
                ctx.lineTo(10.2, 10.2)
                ctx.stroke()
            }
        }

        TextInput {
            id: searchInput
            x: 17
            y: 2.5
            width: parent.width - 24
            height: 13
            text: root.searchText
            onTextChanged: root.searchText = text
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#e3e2e2" : "#212121"
            renderType: Text.NativeRendering
            clip: true

            Text {
                visible: searchInput.text.length === 0
                text: "Search"
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.variableAxes: ({ opsz: 10 })
                color: root.dark ? "#a6a5a5" : "#828282"
                renderType: Text.NativeRendering
            }
        }
    }

    // Filter list area
    Rectangle {
        x: 20
        y: 44
        width: 335
        height: 236
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // + / - square button bar
    Item {
        x: 20
        y: 288
        width: 44
        height: 19

        Canvas {
            id: pmCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var rows = root.dark ? [
                    [1.0, 2.0, "#454343"], [3.0, 2.5, "#444242"], [5.5, 2.0, "#434141"],
                    [7.5, 1.5, "#424040"], [9.0, 2.0, "#413f3f"], [11.0, 2.0, "#403f3f"],
                    [13.0, 1.5, "#3f3e3e"], [14.5, 3.5, "#3f3d3d"]
                ] : [
                    [1.0, 2.5, "#fafafa"], [3.5, 3.5, "#f9f9f9"], [7.0, 2.5, "#f8f8f8"],
                    [9.5, 3.0, "#f7f7f7"], [12.5, 3.5, "#f6f6f6"], [16.0, 2.0, "#f5f5f5"]
                ]
                for (var i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i][2]
                    ctx.fillRect(1, rows[i][0], 42, rows[i][1])
                }
                ctx.fillStyle = root.dark ? "#5b5959" : "#b4b4b4"
                ctx.fillRect(0, 0, 44, 1)
                ctx.fillRect(0, 18, 44, 1)
                ctx.fillRect(0, 0, 1, 19)
                ctx.fillRect(21, 0, 2, 19)
                ctx.fillRect(43, 0, 1, 19)
                ctx.fillStyle = root.dark ? "#e5e5e5" : "#2c2c2c"
                ctx.fillRect(7, 9, 8, 1)
                ctx.fillRect(10.5, 5.5, 1, 8)
                ctx.fillStyle = root.dark ? "#b9b9b9" : "#595959"
                ctx.fillRect(29, 9, 8, 1)
            }
        }

        MouseArea {
            x: 0; y: 0; width: 22; height: 19
            onClicked: root.addClicked()
        }
        MouseArea {
            x: 22; y: 0; width: 22; height: 19
            onClicked: root.removeClicked()
        }
    }

    // Mini Preview checkbox
    Item {
        x: 72
        y: 291
        width: 58
        height: 14

        Canvas {
            id: chkCanvas
            x: 0
            y: 1
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.previewEnabled
                    ? (root.dark ? "#434141" : "#dbdbdb")
                    : (root.dark ? "#393838" : "#e6e6e6")
                ctx.beginPath()
                ctx.roundedRect(0, 0, 12, 12, 3, 3)
                ctx.fill()
                if (root.previewEnabled) {
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.45
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.9, 6.2)
                    ctx.lineTo(5.1, 8.7)
                    ctx.lineTo(9.1, 3.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 16
            y: 0.5
            text: "Preview"
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#e3e2e2" : "#212121"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.previewEnabled = !root.previewEnabled
        }
    }

    // Cancel mini button
    Rectangle {
        x: 376
        y: 289.5
        width: 46.5
        height: 16
        radius: 4
        color: cancelMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // OK mini button
    Rectangle {
        x: 430.5
        y: 289.5
        width: 46.5
        height: 16
        radius: 4
        color: okMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
