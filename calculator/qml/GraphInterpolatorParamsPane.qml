import QtQuick
import Ambrosia

// Grapher.app Interpolator parameters table pane (Interpolator, 450x209).
// Pixel-matched against macOS 27.3 Grapher.app (Interpolator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 209
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var parameters: []

    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerRule: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSubRule: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color headerTick: dark ? "#424242" : "#e5e5e5"
    readonly property color headerText: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

    // Parameter table box (20, 20, 410x169)
    Rectangle {
        x: 20
        y: 20
        width: 410
        height: 169
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        // Header bottom rule + 0.5pt sub-rule
        Rectangle {
            x: 1
            y: 28
            width: 408
            height: 1
            color: root.headerRule
        }
        Rectangle {
            x: 1
            y: 29
            width: 408
            height: 0.5
            color: root.headerSubRule
        }

        // Column divider ticks (box-local x = 29, 136, 233, 327)
        Repeater {
            model: [29, 136, 233, 327]
            Rectangle {
                x: modelData
                y: 7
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
            width: 54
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
