// macOS 27.3 Activity Monitor Process Inspector Memory tab pane (ProcessInspector-Memory_t0i0-513x120).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 513
    implicitHeight: 120

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string realMemorySize: ""
    property string virtualMemorySize: ""
    property string sharedMemorySize: ""
    property string privateMemorySize: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    component MetricRow: Item {
        property string label: ""
        property string value: ""
        x: 20
        width: 473
        height: 20

        Text {
            x: 0
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Text {
            x: 155
            y: 0
            width: parent.width - 155
            text: parent.value
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
    }

    MetricRow { y: 20.5; label: "Real Memory Size:"; value: root.realMemorySize }
    MetricRow { y: 42.5; label: "Virtual Memory Size:"; value: root.virtualMemorySize }
    MetricRow { y: 64.5; label: "Shared Memory Size:"; value: root.sharedMemorySize }
    MetricRow { y: 86.5; label: "Private Memory Size:"; value: root.privateMemorySize }
}
