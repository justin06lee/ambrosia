// TouchAlternativesIntroSheet.qml — macOS 26 Touch & Motion Alternatives onboarding sheet
// Nib: UIKitMacHelper.framework/ActiveInputAlternatives-view-708x390 (708x390)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 708
    implicitHeight: 390
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal getStartedClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 0; y: 20; width: 708; height: 16
        text: "Touch & Motion Alternatives"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 0; y: 45; width: 708; height: 16
        text: "Touch & Motion Alternatives have been automatically enabled for this app. You can change this in Settings."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 305; y: 342; width: 98; height: 28; radius: 14
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Get Started"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.getStartedClicked() }
    }
}
