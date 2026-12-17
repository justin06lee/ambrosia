import QtQuick
import Ambrosia

// Grapher.app Integrator numerical options pane (Integrator, 273x102).
// Pixel-matched against macOS 26 Grapher.app (Integrator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 273
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string tolerance: "1e-20"
    property string maxIterations: "20"
    property string order: "5"

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    // Tolerance
    Text {
        x: 114.5
        y: 8
        width: 58.5
        horizontalAlignment: Text.AlignRight
        text: "Tolerance:"
        font.family: Theme.uiFont
        font.pixelSize: 11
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
        x: 29
        y: 36
        width: 144
        horizontalAlignment: Text.AlignRight
        text: "Max. Number of Iterations:"
        font.family: Theme.uiFont
        font.pixelSize: 11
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
        x: 135.5
        y: 64
        width: 37.5
        horizontalAlignment: Text.AlignRight
        text: "Order:"
        font.family: Theme.uiFont
        font.pixelSize: 11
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
