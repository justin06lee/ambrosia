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
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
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
        font.variableAxes: ({ opsz: 18 })
        color: root.dark ? "#808080" : "#8b8b8b"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 335.5
        y: 222
        width: 114
        height: 24
        radius: 6
        color: btnMa.pressed
               ? (root.dark ? "#444242" : "#dadada")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.actionLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.newFeedbackClicked()
        }
    }
}
