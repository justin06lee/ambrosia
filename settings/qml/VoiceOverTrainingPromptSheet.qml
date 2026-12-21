import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 597
    implicitHeight: 221
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal learnMoreRequested()
    signal useVoiceOverRequested()
    signal turnOffVoiceOverRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Learn More (20, 178, 92.5x24, r=6)
    Rectangle {
        x: 20; y: 178; width: 92.5; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Learn More"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.learnMoreRequested() }
    }

    // Use VoiceOver (311.5, 178, 113.5x24, r=6)
    Rectangle {
        x: 311.5; y: 178; width: 113.5; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Use VoiceOver"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useVoiceOverRequested() }
    }

    // Turn Off VoiceOver (437, 178, 140x24, r=6)
    Rectangle {
        x: 437; y: 178; width: 140; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Turn Off VoiceOver"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.turnOffVoiceOverRequested() }
    }
}
