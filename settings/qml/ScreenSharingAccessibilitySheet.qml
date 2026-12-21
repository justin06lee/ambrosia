import QtQuick
import Ambrosia

// Screen Sharing Enable Accessibility Features sheet (SSConnectionAccessibilityView, 381x373).
// Pixel-matched against macOS 27.3 ScreenSharing.framework (SSConnectionAccessibilityView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 381
    implicitHeight: 373
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var features: []

    signal showAllClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20; y: 20; width: 341
        text: "Enable accessibility features on shared screen?"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Rectangle {
        x: 20; y: 52; width: 341; height: 231
        color: root.dark ? "#1e1e1e" : "#ffffff"
        ListView {
            anchors.fill: parent
            clip: true
            model: root.features
            delegate: Item {
                required property var modelData
                width: 341; height: 24
                Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: typeof modelData === "string" ? modelData : (modelData.name || ""); font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
            }
        }
    }

    Rectangle {
        x: 20; y: 329; width: 76; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Show All"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.showAllClicked() }
    }

    Rectangle {
        x: 240.5; y: 329; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 318.5; y: 329; width: 42.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
