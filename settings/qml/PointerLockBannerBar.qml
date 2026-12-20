// PointerLockBannerBar.qml — Full-screen pointer-lock dismissal banner
// Reference: macOS 27.3 Golden Gate PointerLockBanner-view-864x47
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

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#ffffff" : "#000000"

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
