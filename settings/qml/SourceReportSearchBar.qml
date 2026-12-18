// SourceReportSearchBar.qml — Centered macOS 26 search capsule bar for source report views
// Reference: macOS 26 SourceReportCollectionViewController-view-530x28 (530x28)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 530
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    property string query: ""
    property string placeholderText: "Search"

    signal searchSubmitted(string query)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color mutedColor: dark ? "#9e9e9e" : "#767676"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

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
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.mutedColor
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
            font.pixelSize: 13
            color: root.mutedColor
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
            font.pixelSize: 13
            color: root.textColor
            clip: true
        }
    }
}
