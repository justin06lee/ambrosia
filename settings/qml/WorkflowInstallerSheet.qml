import QtQuick
import Ambrosia

// Workflow / Quick Action Installer sheet, pixel-matched to macOS 27.3
// Automator.framework AMPluginInstaller.nib (522×213 pt).
Rectangle {
    id: root

    implicitWidth: 522
    implicitHeight: 213
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string titleText: "Multiline Label"
    property string subtitleText: "Multiline Label"
    property real progress: 0.0

    signal openInAutomatorClicked()
    signal cancelClicked()
    signal installClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    // Hand-drawn Ambrosia folder/bundle badge (24,16 64×64)
    Canvas {
        x: 24; y: 16; width: 64; height: 64
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            // Back tab plate
            ctx.beginPath()
            ctx.moveTo(6, 8)
            ctx.lineTo(18, 8)
            ctx.quadraticCurveTo(22, 8, 24, 12)
            ctx.lineTo(58, 12)
            ctx.quadraticCurveTo(62, 12, 62, 16)
            ctx.lineTo(62, 50)
            ctx.quadraticCurveTo(62, 55, 57, 55)
            ctx.lineTo(7, 55)
            ctx.quadraticCurveTo(2, 55, 2, 50)
            ctx.lineTo(2, 12)
            ctx.quadraticCurveTo(2, 8, 6, 8)
            ctx.closePath()
            ctx.fillStyle = "#56bcf4"
            ctx.fill()
            // Front folder body
            var grad = ctx.createLinearGradient(0, 16, 0, 56)
            grad.addColorStop(0, "#74d0fb")
            grad.addColorStop(1, "#45b3ee")
            ctx.beginPath()
            ctx.roundedRect(2, 16, 60, 40, 5, 5)
            ctx.fillStyle = grad
            ctx.fill()
        }
    }

    Text {
        x: 108; y: 20; width: 394
        text: root.titleText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 })
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }

    // Determinate progress bar (108,49 394×8, radius 4)
    Rectangle {
        x: 108; y: 49; width: 394; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(394, Math.round(394 * root.progress)))
            height: 8; radius: 4; color: "#aaaaaa"
        }
    }

    Text {
        x: 108; y: 70; width: 394
        text: root.subtitleText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 })
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 108; y: 169; width: 138; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Open in Automator"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openInAutomatorClicked() }
    }
    Rectangle {
        x: 362; y: 169; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 436; y: 169; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Install"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.installClicked() }
    }
}
