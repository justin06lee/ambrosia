// macOS 27.3 Safari Extended Find banner (ExtendedFindBanner-view-510x31).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 510
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string matchCountText: "999/999+"
    property string matchMode: "Begins with"
    property string searchText: ""
    signal modeClicked()
    signal previousClicked()
    signal nextClicked()
    signal doneClicked()

    // Match count: x=85.5..137.0, y=9
    Text {
        x: 85.5
        y: 9
        text: root.matchCountText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Match mode popup pill: x=146..246.5 (w=100.5), y=5.5..25.5 (h=20), r=5
    Rectangle {
        x: 146
        y: 5.5
        width: 100.5
        height: 20
        radius: 5
        color: modeMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.matchMode
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevCanvas
            x: 84.5
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.6)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(8.0, 4.6)
                ctx.moveTo(2.0, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(8.0, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: modeMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.modeClicked()
        }
    }

    // Search capsule: x=253.5..397.5 (w=144), y=4.5..26.5 (h=22), r=11
    Rectangle {
        x: 253.5
        y: 4.5
        width: 144
        height: 22
        radius: 11
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: glassCanvas
            x: 7
            y: 5
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#9e9e9e" : "#767676"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.2, 5.2, 3.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.1, 8.1)
                ctx.lineTo(10.9, 10.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { glassCanvas.requestPaint() }
            }
        }

        Text {
            visible: searchInput.text.length === 0
            x: 21
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.dark ? "#9e9e9e" : "#767676"
            renderType: Text.NativeRendering
        }

        TextInput {
            id: searchInput
            x: 21
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.searchText
            onTextEdited: root.searchText = text
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.dark ? "#fafafa" : "#060606"
            selectByMouse: true
            renderType: Text.NativeRendering
        }
    }

    // Segmented prev/next capsule: x=404.5..442.5 (w=38), y=3.5..27.5 (h=24), r=6
    Rectangle {
        x: 404.5
        y: 3.5
        width: 38
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Rectangle {
            x: 19
            y: 5.5
            width: 1
            height: 13
            color: root.dark ? "#646363" : "#b4b4b4"
        }

        MouseArea {
            x: 0; y: 0; width: 19; height: parent.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previousClicked()
        }
        MouseArea {
            x: 19; y: 0; width: 19; height: parent.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextClicked()
        }
    }

    // Done button: x=450.5..502 (w=51.5), y=3.5..27.5 (h=24), r=6
    Rectangle {
        x: 450.5
        y: 3.5
        width: 51.5
        height: 24
        radius: 6
        color: doneMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
