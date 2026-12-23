// macOS 27.3 Quick Look Simulator split workspace pane — pixel-matched to
// Quick Look Simulator Main.storyboard (simulatorMainWindow, 713x437) in Dark & Light via pixeq.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 713
    implicitHeight: 437
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var items: []
    property int selectedIndex: -1

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#adadad" : "#8a8a8a"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color previewWell: dark ? "#282828" : "#f0f0f0"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Full-width pill search field (20,14 673x22 -> outer 1pt border 19,12 675x26, r: 13)
    Rectangle {
        x: 19
        y: 12
        width: 675
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: qlSimGlass
            x: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.placeholderColor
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
                function onDarkChanged() { qlSimGlass.requestPaint() }
            }
        }

        Text {
            x: 25
            y: 5
            width: parent.width - 34
            height: 16
            text: "Search"
            visible: qlSimInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: qlSimInput
            x: 25
            y: 5
            width: parent.width - 34
            height: 16
            text: root.searchQuery
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.searchQuery = text
        }
    }

    // Left bordered list view (20,44 275x373)
    Rectangle {
        x: 20
        y: 44
        width: 275
        height: 373
        color: root.listFill
        border.width: 1
        border.color: root.listBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.items
            delegate: Rectangle {
                width: parent ? parent.width : 0
                height: 24
                color: index === root.selectedIndex
                    ? Theme.accent.bg
                    : "transparent"
                Text {
                    x: 10
                    width: parent.width - 20
                    height: parent.height
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Right preview surface well (303,44 390x373)
    Rectangle {
        x: 303
        y: 44
        width: 390
        height: 373
        color: root.previewWell
    }
}
