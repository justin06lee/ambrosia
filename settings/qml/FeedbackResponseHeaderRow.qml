// FeedbackResponseHeaderRow — macOS 26 FBASubmittedResponseViewController-view-491x26
// Submitted feedback section header label ("RESPONSE").
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 491
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string title: "RESPONSE"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0; y: 1
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }
}
