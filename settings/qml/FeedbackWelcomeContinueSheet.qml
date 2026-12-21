// FeedbackWelcomeContinueSheet — macOS 27.3 FBAWelcomeWindowController-win-646x433
// Feedback Assistant welcome sheet with centered Continue pill button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 646
    implicitHeight: 433
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal continued()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 282; y: 400; width: 82.5; height: 28; radius: 14
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
