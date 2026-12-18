// macOS 26 Feedback Assistant empty selection pane (FBANoResponseViewController-view-785x468).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 785
    implicitHeight: 468

    property bool isDark: Theme.dark
    property string emptyTitle: "No Feedback Selected"
    property string actionLabel: "New Feedback"
    signal newFeedbackClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 192
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.emptyTitle
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
        color: root.isDark ? "#808080" : "#8b8b8b"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 335.5
        y: 222
        width: 114
        height: 24
        radius: 6
        color: btnMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.actionLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.newFeedbackClicked()
        }
    }
}
