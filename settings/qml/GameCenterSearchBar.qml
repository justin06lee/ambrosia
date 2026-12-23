// macOS 27.3 Game Center pill Search bar — pixel-matched to GKSearchBarView.nib (546×55)
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string query: ""
    property string placeholderText: "Search"

    signal searchSubmitted(string text)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color inputText: dark ? "#fbfbfb" : "#050505"
    readonly property color iconColor: dark ? "#9c9c9c" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Pill search field (20,15.5 506x24 -> outer 1pt border 19,14.5 508x26, r: 13)
    Rectangle {
        x: 19
        y: 14.5
        width: 508
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: gkSearchGlass
            x: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.iconColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.8, 8.8)
                ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { gkSearchGlass.requestPaint() }
            }
        }

        Text {
            x: 25
            y: 5
            width: 458
            height: 16
            text: root.placeholderText
            visible: gkInput.text.length === 0 && root.placeholderText.length > 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.iconColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: gkInput
            x: 25
            y: 5
            width: 458
            height: 16
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.query = text
            onAccepted: root.searchSubmitted(text)
        }

        Rectangle {
            visible: gkInput.text.length > 0
            x: 486
            y: 6
            width: 14
            height: 14
            radius: 7
            color: root.iconColor
            Text {
                anchors.centerIn: parent
                text: "×"
                font.family: Theme.uiFont
                font.pixelSize: 10
                font.weight: Font.Bold
                color: root.fieldFill
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    gkInput.text = ""
                    root.query = ""
                }
            }
        }
    }
}
