// macOS 27.3 ImageCaptureCore device browser section header (IKDeviceBrowserHeaderView.nib 200×32 pt).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 32

    property bool dark: Theme.dark
    property bool isDark: dark
    property string headerText: "HEADER"
    property string countText: "0"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 8.5
        text: root.headerText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 8.5
        width: 191
        text: root.countText
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#d1d1d1" : "#3d3d3d"
        renderType: Text.NativeRendering
    }
}
