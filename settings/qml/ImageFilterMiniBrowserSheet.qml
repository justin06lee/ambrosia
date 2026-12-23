import QtQuick
import Ambrosia

// macOS 27.3 ImageKit Mini Filter Browser — pixel-matched to FilterBrowserIKUISizeMini.nib (497x327pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string searchQuery: ""
    property bool previewEnabled: true
    signal addCollection()
    signal removeCollection()
    signal cancelled()
    signal accepted()

    width: 497
    height: 327
    implicitWidth: 497
    implicitHeight: 327
    color: dark ? "#242222" : "#ffffff"

    // Search capsule
    Rectangle {
        id: searchBox
        x: 19
        y: 19
        width: 273
        height: 18
        radius: 9
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: glassCanvas
            x: 4
            y: 2
            width: 12
            height: 14
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#a6a5a5" : "#828282"
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.2, 6.2, 3.2, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(7.6, 8.6)
                ctx.lineTo(10.2, 11.2)
                ctx.stroke()
            }
        }

        TextInput {
            id: searchInput
            x: 17
            y: 3
            width: parent.width - 24
            height: 12
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#e3e2e2" : "#212121"
            verticalAlignment: TextInput.AlignVCenter
            clip: true

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: "Search"
                visible: searchInput.text.length === 0
                font.family: Theme.uiFont
                font.pixelSize: 10
                color: root.dark ? "#a6a5a5" : "#828282"
            }
        }
    }

    // Filter browser list/pane container
    Rectangle {
        x: 20
        y: 44
        width: 335
        height: 236
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // Add/Remove segmented square control (+ / -) drawn via Canvas for exact alpha=255 gradient
    Item {
        id: segWrap
        x: 20
        y: 288
        width: 44
        height: 19

        Canvas {
            id: segCanvas
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var rows = isDark ? [
                    [1.0, 2.0, "#454343"], [3.0, 2.5, "#444242"], [5.5, 2.0, "#434141"],
                    [7.5, 1.5, "#424040"], [9.0, 2.0, "#413f3f"], [11.0, 2.0, "#403f3f"],
                    [13.0, 1.5, "#3f3e3e"], [14.5, 3.5, "#3f3d3d"]
                ] : [
                    [1.0, 2.5, "#fafafa"], [3.5, 3.5, "#f9f9f9"], [7.0, 2.5, "#f8f8f8"],
                    [9.5, 3.0, "#f7f7f7"], [12.5, 3.5, "#f6f6f6"], [16.0, 2.0, "#f5f5f5"]
                ]
                for (var i = 0; i < rows.length; i++) {
                    ctx.fillStyle = rows[i][2]
                    ctx.fillRect(1, rows[i][0], width - 2, rows[i][1])
                }

                // Outer 1pt border and middle 2pt divider
                ctx.fillStyle = isDark ? "#5b5959" : "#b4b4b4"
                ctx.fillRect(0, 0, width, 1)
                ctx.fillRect(0, height - 1, width, 1)
                ctx.fillRect(0, 0, 1, height)
                ctx.fillRect(width - 1, 0, 1, height)
                ctx.fillRect(21, 1, 2, height - 2)

                // '+' glyph centered in left segment
                ctx.fillStyle = isDark ? "#e5e5e5" : "#2c2c2c"
                ctx.fillRect(7, 9, 8, 1)
                ctx.fillRect(10.5, 5.5, 1, 8)

                // '-' glyph centered in right segment
                ctx.fillStyle = isDark ? "#b9b9b9" : "#595959"
                ctx.fillRect(29, 9, 8, 1)
            }
        }

        MouseArea {
            x: 0; y: 0; width: 22; height: parent.height
            onClicked: root.addCollection()
        }
        MouseArea {
            x: 22; y: 0; width: 22; height: parent.height
            onClicked: root.removeCollection()
        }
    }

    // Preview checkbox
    Item {
        x: 72
        y: 292
        width: 56
        height: 12

        Rectangle {
            id: cbBox
            width: 12
            height: 12
            radius: 3
            color: root.previewEnabled
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: cbCheck
                anchors.fill: parent
                visible: root.previewEnabled
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.0, 6.2)
                    ctx.lineTo(5.2, 8.6)
                    ctx.lineTo(9.2, 3.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 16
            y: 0
            text: "Preview"
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#e3e2e2" : "#212121"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.previewEnabled = !root.previewEnabled
        }
    }

    // Cancel button
    Rectangle {
        x: 376
        y: 289.5
        width: 46.5
        height: 16
        radius: 4
        color: cancelArea.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 430.5
        y: 289.5
        width: 46.5
        height: 16
        radius: 4
        color: okArea.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
