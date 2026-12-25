import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Audio MIDI Setup — MIDI Device Inspector > MIDI-CI tab (491×266)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool retrieving: true
    property string statusText: qsTr("Retrieving MIDI Capabilities...")
    property var sources: [qsTr("Source Name")]
    property int selectedSourceIndex: 0
    property string protocolsText: qsTr("-")
    property string propertiesText: qsTr("-")
    property string profilesText: qsTr("-")

    signal cancelRetrieval()
    signal sourceSelected(int index)

    implicitWidth: 491
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    onDarkChanged: {
        spinnerCanvas.requestPaint()
        cancelCanvas.requestPaint()
        popupChevronCanvas.requestPaint()
    }

    // Top status row: spinner + "Retrieving MIDI Capabilities..." + cancel circle-x
    Canvas {
        id: spinnerCanvas
        x: 132
        y: 12
        width: 16
        height: 16
        visible: root.retrieving
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            var spokes = 8
            var darkPalette = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightPalette = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var pal = root.dark ? darkPalette : lightPalette
            ctx.lineCap = "round"
            ctx.lineWidth = 1.8
            for (var i = 0; i < spokes; i++) {
                var a = (i * Math.PI * 2) / spokes - Math.PI / 2
                ctx.strokeStyle = pal[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 7.1, cy + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 158
        y: 12
        visible: root.retrieving
        text: root.statusText
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Item {
        x: 345.5
        y: 13.5
        width: 13
        height: 13
        visible: root.retrieving

        Canvas {
            id: cancelCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = root.dk ? "#9d9d9d" : "#878787"
                ctx.beginPath()
                ctx.arc(6.5, 6.5, 6.2, 0, Math.PI * 2)
                ctx.fill()
                ctx.strokeStyle = root.dark ? "#1e1e1e" : "#ffffff"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 4.2)
                ctx.lineTo(8.8, 8.8)
                ctx.moveTo(8.8, 4.2)
                ctx.lineTo(4.2, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.retrieving = false
                root.cancelRetrieval()
            }
        }
    }

    // Source row
    Text {
        x: 30
        y: 40
        text: qsTr("Source:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Source popup button (81.5, 36.5, 129×24, r=6)
    Rectangle {
        id: sourcePopup
        x: 81.5
        y: 36.5
        width: 129
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.sources.length > 0
                ? root.sources[Math.max(0, Math.min(root.selectedSourceIndex, root.sources.length - 1))]
                : ""
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: popupChevronCanvas
            x: parent.width - 20
            y: 4
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.5, 6.2)
                ctx.lineTo(7.5, 3.2)
                ctx.lineTo(10.5, 6.2)
                ctx.moveTo(4.5, 9.8)
                ctx.lineTo(7.5, 12.8)
                ctx.lineTo(10.5, 9.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.sources.length > 1) {
                    root.selectedSourceIndex = (root.selectedSourceIndex + 1) % root.sources.length
                    root.sourceSelected(root.selectedSourceIndex)
                }
            }
        }
    }

    // Protocols card
    Text {
        x: 30
        y: 70
        text: qsTr("Protocols")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 81
        width: 221.5
        height: 36
        radius: 10
        color: root.dark ? "#282828" : "#f9f9f9"

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.protocolsText
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
    }

    // Properties card
    Text {
        x: 260
        y: 70
        text: qsTr("Properties")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 249.5
        y: 81
        width: 221.5
        height: 36
        radius: 10
        color: root.dark ? "#282828" : "#f9f9f9"

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.propertiesText
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
    }

    // Profiles card
    Text {
        x: 30
        y: 130
        text: qsTr("Profiles")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 141
        width: 451
        height: 36
        radius: 10
        color: root.dark ? "#282828" : "#f9f9f9"

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.profilesText
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
    }
}
