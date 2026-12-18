// FeedbackWelcomeContinueSheet — macOS 26 FBAWelcomeWindowController-win-646x433
// Feedback Assistant welcome sheet with centered Continue pill button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 646
    implicitHeight: 433
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal continued()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 282; y: 400; width: 82.5; height: 28; radius: 14
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
