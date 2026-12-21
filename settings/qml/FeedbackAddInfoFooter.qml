// FeedbackAddInfoFooter.qml — macOS 27.3 Feedback Assistant Response Detail footer
// Nib: Feedback Assistant.app/FBAResponseDetailViewController-view-420x108 (420x108)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 420
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal addInfoClicked()

    readonly property color labelInk: dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Text {
        x: 135; y: 20; width: 155; height: 16
        text: "Have something to add?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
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
            font.weight: Font.Normal
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addInfoClicked()
        }
    }
}
