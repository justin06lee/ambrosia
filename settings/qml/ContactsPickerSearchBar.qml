// macOS 26 Contacts Picker search bar — pixel-matched to
// ContactsUI CNContactPicker-view-352x22 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 352
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string query: ""

    signal queryEdited(string text)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: -1
        y: -2
        width: parent.width + 2
        height: 26
        radius: 13
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        Canvas {
            id: glass
            x: 7.5
            y: 6.5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#9e9e9e" : "#757575"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.6, 5.6, 4.4, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.0, 9.0)
                ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { glass.requestPaint() }
            }
        }

        Text {
            visible: root.query.length === 0
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#9e9e9e" : "#757575"
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 25
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.query = text
                root.queryEdited(text)
            }
        }
    }
}
