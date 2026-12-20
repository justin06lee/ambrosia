// FeedbackResponseHeaderRow — macOS 27.3 FBASubmittedResponseViewController-view-491x26
// Submitted feedback section header label ("RESPONSE").
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 491
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string title: "RESPONSE"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0; y: 1
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fbfbfb" : "#050505"
    }
}
