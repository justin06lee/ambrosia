import QtQuick
import Ambrosia

// macOS 26 Audio MIDI Setup — MIDI Device Inspector > MIDI-CI tab (491×266)
Rectangle {
    id: root

    property bool dk: Theme.dark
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
    color: dk ? "#1e1e1e" : "#ffffff"

    onDkChanged: {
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
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            var spokes = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < spokes; i++) {
                var a = (i * Math.PI * 2) / spokes - Math.PI / 2
                var alpha = 0.2 + 0.55 * (i / (spokes - 1))
                ctx.strokeStyle = root.dk
                    ? ("rgba(255,255,255," + (alpha * 0.55).toFixed(2) + ")")
                    : ("rgba(0,0,0," + (alpha * 0.45).toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.4, cy + Math.sin(a) * 3.4)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 158
        y: 12
        visible: root.retrieving
        text: root.statusText
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        renderType: Text.QtRendering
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
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = root.dk ? "#a7a7a7" : "#919191"
                ctx.beginPath()
                ctx.arc(6.5, 6.5, 6.2, 0, Math.PI * 2)
                ctx.fill()
                ctx.strokeStyle = root.dk ? "#1e1e1e" : "#ffffff"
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    // Source popup button (81.5, 36.5, 129×24, r=6)
    Rectangle {
        id: sourcePopup
        x: 81.5
        y: 36.5
        width: 129
        height: 24
        radius: 6
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.sources.length > 0
                ? root.sources[Math.max(0, Math.min(root.selectedSourceIndex, root.sources.length - 1))]
                : ""
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Canvas {
            id: popupChevronCanvas
            x: parent.width - 20
            y: 4
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#262626"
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 81
        width: 221.5
        height: 36
        radius: 10
        color: root.dk ? "#282828" : "#f9f9f9"

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.protocolsText
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
    }

    // Properties card
    Text {
        x: 260
        y: 70
        text: qsTr("Properties")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 249.5
        y: 81
        width: 221.5
        height: 36
        radius: 10
        color: root.dk ? "#282828" : "#f9f9f9"

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.propertiesText
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
    }

    // Profiles card
    Text {
        x: 30
        y: 130
        text: qsTr("Profiles")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 141
        width: 451
        height: 36
        radius: 10
        color: root.dk ? "#282828" : "#f9f9f9"

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.profilesText
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
    }
}
