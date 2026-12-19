// macOS 26 Camera not available placeholder banner (CameraNotAvailableView-view-485x271).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 485
    implicitHeight: 271

    property bool isDark: Theme.dark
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
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
