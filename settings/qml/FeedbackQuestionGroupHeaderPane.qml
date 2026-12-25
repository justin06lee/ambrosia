import QtQuick
import Ambrosia

// Feedback Assistant Question Group Header Pane (FBAQuestionGroupStubViewController.nib, 507x340).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 507
    implicitHeight: 340
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string groupTitle: "Group Title <no loc>"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color titleMuted: "#666666"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: parent.width
        height: 19
        text: root.groupTitle
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.variableAxes: ({ opsz: 16 })
        color: root.titleMuted
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
}
