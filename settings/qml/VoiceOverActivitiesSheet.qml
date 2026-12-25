import QtQuick
import Ambrosia

// VoiceOver Utility Activities Detail Sheet (ActivitiesView.nib, 594x496).
// Pixel-matched against macOS 27.3 Golden Gate VoiceOver Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 594
    implicitHeight: 496
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string heading: "<DO NOT LOC>"
    property string doneLabel: "Done"

    signal helpRequested()
    signal doneClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color cardFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 8
        y: 20
        width: 578
        height: 17
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Main grouped activity settings card (x=20, y=45, w=554, h=406)
    Rectangle {
        id: contentHost
        x: 20
        y: 45
        width: 554
        height: 406
        radius: 10
        color: root.cardFill
    }

    // Circular ? help button (x=20, y=461, 24x24)
    Rectangle {
        x: 20
        y: 461
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Done button (x=518, y=461, 56x24)
    Rectangle {
        x: 518
        y: 461
        width: 56
        height: 24
        radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.doneLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
