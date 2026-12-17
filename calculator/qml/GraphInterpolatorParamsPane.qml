import QtQuick
import Ambrosia

// Grapher.app Interpolator parameters table pane (Interpolator, 450x209).
// Pixel-matched against macOS 26 Grapher.app (Interpolator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 209
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var parameters: []

    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerRule: dark ? "#383838" : "#e5e5e5"
    readonly property color headerTick: dark ? "#424242" : "#e5e5e5"
    readonly property color headerText: dark ? "#ffffff" : "#272727"
    readonly property color labelText: dark ? "#ffffff" : "#000000"

    // Parameter table box (20, 20, 410x169)
    Rectangle {
        x: 20
        y: 20
        width: 410
        height: 169
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        // Header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: 408
            height: 1
            color: root.headerRule
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 408
            height: 0.5
            color: "#2e2e2e"
        }

        // Column divider ticks (absolute x = 49, 156, 253, 347 -> box-local x = 29, 136, 233, 327)
        Repeater {
            model: [29, 136, 233, 327]
            Rectangle {
                x: modelData
                y: 7.5
                width: 1
                height: 15
                color: root.headerTick
            }
        }

        // Column headers
        Text {
            x: 35
            y: 8
            text: "Parameter"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 142
            y: 8
            text: "Initial Value"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 238.5
            y: 8
            text: "Value"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }
        Text {
            x: 333
            y: 8
            width: 72
            text: "Uncertainty"
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }

        ListView {
            x: 1
            y: 30
            width: 408
            height: 138
            clip: true
            model: root.parameters
            delegate: Row {
                width: 408
                height: 20
                Item { width: 29; height: 20 }
                Text {
                    width: 107
                    leftPadding: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                    elide: Text.ElideRight
                }
                Text {
                    width: 97
                    leftPadding: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.initial || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                }
                Text {
                    width: 94
                    leftPadding: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.value || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                }
                Text {
                    width: 80
                    leftPadding: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.uncertainty || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.labelText
                }
            }
        }
    }
}
