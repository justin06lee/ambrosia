// DeviceSyncLoadingPane.qml — Centered loading state pane for device sync views
// Reference: macOS 26 LoadingViewController-view-480x272 (480x272)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    property string loadingText: "Loading..."

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 117
        text: root.loadingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }
}
