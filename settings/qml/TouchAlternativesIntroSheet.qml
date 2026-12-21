// TouchAlternativesIntroSheet.qml — macOS 27.3 Touch & Motion Alternatives onboarding sheet
// Nib: UIKitMacHelper.framework/ActiveInputAlternatives (708x390)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 708
    implicitHeight: 390
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    signal getStartedClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
