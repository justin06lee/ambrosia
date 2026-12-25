// SourceReportSearchBar.qml — Centered macOS 27.3 search capsule bar for source report views
// Reference: macOS 27.3 Console.app/SourceReportCollectionViewController (530x28)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 530
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string query: ""
    property string placeholderText: "Search"

    signal searchSubmitted(string query)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color mutedColor: dark ? "#adadad" : "#8a8a8a"
    readonly property color iconColor: dark ? "#a8a8a8" : "#808080"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 171.5
        y: 3
        width: 187
        height: 22
        radius: 11
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: loupeCanvas
            x: 6
            y: 4
            width: 14
            height: 14

            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.iconColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 3.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.7, 8.7)
                ctx.lineTo(11.6, 11.6)
                ctx.stroke()
            }

            Connections {
                target: root
                function onDarkChanged() { loupeCanvas.requestPaint() }
            }
        }

        Text {
            x: 19
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text.length === 0
            text: root.placeholderText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.mutedColor
            renderType: Text.NativeRendering
        }

        TextInput {
            id: searchInput
            x: 19
            y: 0
            width: parent.width - 26
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            onTextEdited: root.query = text
            onAccepted: root.searchSubmitted(text)
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textColor
            renderType: Text.NativeRendering
            clip: true
        }
    }
}
