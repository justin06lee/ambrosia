// PrivacyAccessGrantNotice.qml — Privacy & Security system settings access instruction notice
// Reference: macOS 27.3 SecurityWarning-view-340x32 (340x32)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 340
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property string noticeText: "Grant access to this application in Privacy & Security settings, located in System Settings."

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#ffffff" : "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 3
        y: 1
        width: 334
        wrapMode: Text.WordWrap
        lineHeight: 1.06
        text: root.noticeText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }
}
