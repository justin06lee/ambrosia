import QtQuick
import Ambrosia

// macOS 26 QuickTime Player — Open Location sheet (MGOpenURLPanel-win-500x101, 500×101)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property string movieUrl: ""
    property var recentUrls: []
    property bool menuOpen: false

    signal canceled()
    signal opened(string url)

    implicitWidth: 500
    implicitHeight: 101
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#f6f6f6"

    onDkChanged: comboChevronCanvas.requestPaint()

    Text {
        x: 20.5
        y: 24.5
        text: qsTr("Movie Location:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    // Combo box (122.5, 19, 358.5×26, r=6)
    Rectangle {
        x: 122.5
        y: 19
        width: 358.5
        height: 26
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: urlInput.text.length === 0
            text: qsTr("https://")
            color: root.dk ? "#989898" : "#787878"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        TextInput {
            id: urlInput
            anchors.left: parent.left
            anchors.right: dropBtn.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.movieUrl
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
            onTextEdited: root.movieUrl = text
            onAccepted: root.opened(root.movieUrl)
        }

        // Trailing dropdown button (local x=330, y=4, 23.5×17.5, r=4)
        Rectangle {
            id: dropBtn
            x: 330
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.dk ? "#2b2b2b" : "#e8e8e8"

            Canvas {
                id: comboChevronCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#dfdfdf" : "#262626"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.0, 6.8)
                    ctx.lineTo(11.75, 10.6)
                    ctx.lineTo(15.5, 6.8)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.menuOpen = !root.menuOpen
            }
        }
    }

    // Cancel button (336, 57, 66×24, r=6)
    Rectangle {
        x: 336
        y: 57
        width: 66
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Open button (414, 57, 66×24, r=6)
    Rectangle {
        x: 414
        y: 57
        width: 66
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Open")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.opened(root.movieUrl)
        }
    }
}
