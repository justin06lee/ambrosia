// macOS 27.3 Camera not available placeholder banner (CameraNotAvailableView-view-485x271).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 485
    implicitHeight: 271
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string message: "No camera available"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 112.5
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }
}
