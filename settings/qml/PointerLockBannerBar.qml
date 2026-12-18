// PointerLockBannerBar.qml — Full-screen pointer-lock dismissal banner
// Reference: macOS 26 PointerLockBanner-view-864x47
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 864
    implicitHeight: 47
    width: implicitWidth
    height: implicitHeight

    property string message: "Your mouse pointer is hidden. Press Esc (Escape) once to dismiss this banner. Press Esc again to reveal your mouse pointer."
    signal dismissed()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

    Keys.onEscapePressed: root.dismissed()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor

        Text {
            x: 20
            y: 16
            text: root.message
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
        }
    }
}
