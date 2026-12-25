import QtQuick
import Ambrosia

// Feedback Assistant Draft Window Chrome (FBADraftWindowController.nib, 1028x658).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 1028
    implicitHeight: 658
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string statusText: ""
    property string continueLabel: "Continue"

    signal helpClicked()
    signal continueClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Footer separator rule (0, 593.5, 1028x1)
    Rectangle {
        x: 0
        y: 593.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    // Bottom-left circular ? help button (20, 614, 24x24)
    Rectangle {
        x: 20
        y: 614
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 14 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Optional footer status text
    Text {
        visible: root.statusText.length > 0
        x: 78
        y: 618
        width: 400
        height: 16
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Continue button (929.5, 614, 78.5x24)
    Rectangle {
        x: 929.5
        y: 614
        width: 78.5
        height: 24
        radius: 6
        color: contMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.continueLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continueClicked()
        }
    }
}
