import QtQuick
import Ambrosia

// AppKit Classic Preferences Window Host (AppKit.framework/NSPreferences.nib, 600x400).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 600
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string emptyMessage: "Select a button first!"

    signal helpClicked()
    signal applyClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color mutedHeading: "#686868"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Centered empty preference pane placeholder (0, 0, 600x340)
    Text {
        x: 180
        y: 159.5
        width: 240
        height: 21
        text: root.emptyMessage
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 18 })
        color: root.mutedHeading
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Circular ? help button (20, 356, 24x24)
    Rectangle {
        x: 20
        y: 356
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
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

    component ActionButton: Rectangle {
        property string label: ""
        signal triggered()
        y: 356
        width: 66
        height: 24
        radius: 6
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    ActionButton { x: 358; label: "Apply"; onTriggered: root.applyClicked() }
    ActionButton { x: 436; label: "Cancel"; onTriggered: root.cancelClicked() }
    ActionButton { x: 514; label: "OK"; onTriggered: root.okClicked() }
}
