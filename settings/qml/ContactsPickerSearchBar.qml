// macOS 27.3 Contacts Picker search bar — pixel-matched to
// ContactsUI CNContactPicker.nib (352×22 pt) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 352
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string query: ""

    signal queryEdited(string text)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 0
        y: -1
        width: parent.width
        height: 24
        radius: 12
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        Canvas {
            id: glass
            x: 6.5
            y: 5.5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#9e9e9e" : "#777777"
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
            x: 24.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.dk ? "#9e9e9e" : "#777777"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 24.5
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            onTextEdited: {
                root.query = text
                root.queryEdited(text)
            }
        }
    }
}
