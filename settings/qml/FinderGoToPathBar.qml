// FinderGoToPathBar.qml — Finder Go to Folder path entry bar with inline completion and clear button
// Reference: macOS 26 GotoWindow-win-460x50 (opaque 460x36)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property string pathText: "Enter a Path"
    property string completionText: "Completion"

    signal pathSubmitted(string path)
    signal cleared()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#282828" : "#f0f0f0"
    readonly property color textColor: dark ? "#fdfdfd" : "#121212"
    readonly property color completionColor: dark ? "#414141" : "#bfbfbf"
    readonly property color clearCircleColor: dark ? "#7c7c7c" : "#808080"
    readonly property color dividerColor: dark ? "#424242" : "#d8d8d8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        id: completionLabel
        x: 103.5
        y: 9
        visible: root.completionText.length > 0
        text: root.completionText
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.completionColor
    }

    TextInput {
        id: pathInput
        x: 17
        y: 0
        width: 404
        height: 34.5
        verticalAlignment: TextInput.AlignVCenter
        text: root.pathText
        onTextEdited: root.pathText = text
        onAccepted: root.pathSubmitted(text)
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.textColor
        clip: true
    }

    // Circular clear button
    Rectangle {
        x: 429
        y: 11
        width: 14
        height: 14
        radius: 7
        color: root.clearCircleColor

        Canvas {
            id: clearCross
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.bgColor
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.5, 4.5)
                ctx.lineTo(9.5, 9.5)
                ctx.moveTo(9.5, 4.5)
                ctx.lineTo(4.5, 9.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { clearCross.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.pathText = ""
                root.completionText = ""
                root.cleared()
            }
        }
    }

    Rectangle {
        x: 0
        y: 34.5
        width: parent.width
        height: 1
        color: root.dividerColor
    }
}
