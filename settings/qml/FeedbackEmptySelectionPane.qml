// macOS 27.3 Feedback Assistant empty selection pane (FBANoResponseViewController-view-785x468).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 785
    implicitHeight: 468
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string emptyTitle: "No Feedback Selected"
    property string actionLabel: "New Feedback"
    signal newFeedbackClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0
        y: 193
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.emptyTitle
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
        color: root.dark ? "#808080" : "#8b8b8b"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 335.5
        y: 222
        width: 114
        height: 24
        radius: 6
        color: btnMa.pressed
               ? (root.dark ? "#444242" : "#dadada")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.actionLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#e0e0e0" : "#242424"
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
