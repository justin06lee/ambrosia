import QtQuick
import Ambrosia

// VoiceOver Audio Setting Confirmation sheet, pixel-matched to macOS 27.3
// VoiceOver Utility SoundView.nib (463×165 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 463
    implicitHeight: 165
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string countdownText: "Reverting to previous audio setting in 15 seconds."

    signal revertClicked()
    signal confirmClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 19; y: 20; width: 420; height: 16
        text: "Confirm new audio setting"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 19; y: 44; width: 395; height: 32
        text: "Click Confirm to use the new audio setting. Click Revert to revert to the previous audio setting."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        x: 19; y: 91; width: 420; height: 16
        text: root.countdownText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 290; y: 122; width: 63.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Revert"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.revertClicked() }
    }

    Rectangle {
        x: 370.5; y: 122; width: 72.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Confirm"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.confirmClicked() }
    }
}
