import QtQuick
import Ambrosia

// macOS 27.3 QuickTime Player — Open Location sheet (MGOpenURLPanel-win-500x101, 500×101)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string movieUrl: ""
    property var recentUrls: []
    property bool menuOpen: false

    signal canceled()
    signal opened(string url)

    implicitWidth: 500
    implicitHeight: 101
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    onDarkChanged: comboChevronCanvas.requestPaint()

    Text {
        x: 20.5
        y: 24.5
        text: qsTr("Movie Location:")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Combo box (122.5, 19, 358.5×26, r=6)
    Rectangle {
        x: 122.5
        y: 19
        width: 358.5
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: urlInput.text.length === 0
            text: qsTr("https://")
            color: root.dark ? "#adadad" : "#8a8a8a"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            color: root.dark ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            color: root.dark ? "#303030" : "#e3e3e3"

            Canvas {
                id: comboChevronCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Open")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.opened(root.movieUrl)
        }
    }
}
