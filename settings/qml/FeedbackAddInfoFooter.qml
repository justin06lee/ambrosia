// FeedbackAddInfoFooter.qml — macOS 26 Feedback Assistant Response Detail footer
// Nib: Feedback Assistant.app/FBAResponseDetailViewController-view-420x104 (420x108)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal addInfoClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 135; y: 20; width: 155; height: 16
        text: "Have something to add?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 132.5; y: 44; width: 155.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Add More Information"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addInfoClicked()
        }
    }
}
