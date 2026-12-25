import QtQuick
import Ambrosia

// Automator Plugin Installer Folder Action Bar (Automator.framework/AMPluginInstallerAccessoryView.nib, 423x28).
// Pixel-matched against macOS 27.3 Golden Gate Automator.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 423
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string promptText: "Folder Action will be attached to:"
    property string selectedFolder: ""

    signal folderPopupClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 6
        width: 203.5
        height: 16
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    // AMPathPopUpButton (207.5, 2, 215.5x24)
    Rectangle {
        x: 207.5
        y: 2
        width: 215.5
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedFolder
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textControl
            elide: Text.ElideRight
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.8, 4.4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.folderPopupClicked()
        }
    }
}
