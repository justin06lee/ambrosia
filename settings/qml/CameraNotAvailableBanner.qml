// macOS 27.3 Camera not available placeholder banner (CameraNotAvailableView-view-485x271).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 485
    implicitHeight: 271
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string message: "No camera available"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 112.5
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }
}
