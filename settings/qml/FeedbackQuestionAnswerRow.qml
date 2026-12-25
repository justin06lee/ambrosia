import QtQuick
import Ambrosia

// Feedback Assistant Question-Answer Pair Row (FBAQuestionAnswerPairViewController.nib, 626x33).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 626
    implicitHeight: 33
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string questionTitle: "<no loc> Question Title:"
    property string responseText: "<no loc> Response Paragraph"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: parent.width
        height: 16
        text: root.questionTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 17
        width: parent.width
        height: 16
        text: root.responseText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
}
