// macOS 27.3 Wireless Diagnostics create-report progress pane (WDCreateReport-view-446x306).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 446
    implicitHeight: 306

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string statusText: "Creating diagnostics report..."
    property real progress: 0.0

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 20.5
        text: "Wireless Diagnostics is gathering information about your system\nand collecting relevant files. This may take several minutes to\ncomplete."
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 80.5
        text: "When finished, a diagnostics report will be created in /var/tmp."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#d2d2d2" : "#404040"
        renderType: Text.NativeRendering
    }

    Text {
        x: 40
        y: 136.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Normal
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 40
        y: 166
        width: 366
        height: 8
        radius: 4
        color: root.dark ? "#353333" : "#f0f0f0"
        border.width: 0.5
        border.color: root.dark ? "#3d3b3b" : "#dfdfdf"
        clip: true

        Rectangle {
            x: root.progress > 0.0 ? 0 : -4
            y: 0
            width: root.progress > 0.0 ? Math.max(8, Math.min(366, Math.round(366 * root.progress))) : 8
            height: 8
            radius: 4
            color: root.progress > 0.0 ? "#0a84ff" : (root.dark ? "#6e6c6c" : "#a8a8a8")
        }
    }
}
