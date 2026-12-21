import QtQuick
import Ambrosia

// Grapher.app Integrator numerical options pane (Integrator, 273x102).
// Pixel-matched against macOS 27.3 Grapher.app (Integrator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 273
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string tolerance: "1e-20"
    property string maxIterations: "20"
    property string order: "5"

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    // Tolerance
    Text {
        x: 112.5
        y: 8
        width: 58.5
        horizontalAlignment: Text.AlignRight
        text: "Tolerance:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelText
    }
    Rectangle {
        x: 178
        y: 3
        width: 76
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.tolerance
            onTextEdited: root.tolerance = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
            clip: true
        }
    }

    // Max. Number of Iterations
    Text {
        x: 27
        y: 36
        width: 144
        horizontalAlignment: Text.AlignRight
        text: "Max. Number of Iterations:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelText
    }
    Rectangle {
        x: 178
        y: 31
        width: 47
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.maxIterations
            onTextEdited: root.maxIterations = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
            clip: true
        }
    }

    // Order
    Text {
        x: 133.5
        y: 64
        width: 37.5
        horizontalAlignment: Text.AlignRight
        text: "Order:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelText
    }
    Rectangle {
        x: 178
        y: 59
        width: 47
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.order
            onTextEdited: root.order = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
            clip: true
        }
    }
}
