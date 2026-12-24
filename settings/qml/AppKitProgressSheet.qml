import QtQuick
import Ambrosia

// AppKit Standard Progress Sheet (AppKit.framework/NSProgressPanel.nib, 332x88).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 332
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string messageText: ""
    property real progress: 0.0

    signal cancelClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color trackRim: dk ? "#3d3b3b" : "#dfdfdf"
    readonly property color trackFill: dk ? "#353333" : "#f0f0f0"
    readonly property color capFill: "#aaaaaa"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        visible: root.messageText.length > 0
        x: 20
        y: 20
        width: 292
        height: 16
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Nested-rim 8pt progress bar (20, 52, 218x8)
    Rectangle {
        x: 20
        y: 52
        width: 218
        height: 8
        radius: 4
        color: root.trackRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
            clip: true

            Rectangle {
                x: 0
                y: 0
                height: parent.height
                width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
                radius: 3.5
                color: root.capFill
            }
        }
    }

    Rectangle {
        x: 246
        y: 44
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }
}
