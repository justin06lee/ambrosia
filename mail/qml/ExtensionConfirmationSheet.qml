import QtQuick
import Ambrosia

// Mail Extension enablement confirmation sheet, pixel-matched to macOS 26
// Mail's ExtensionEnablementConfirmation.nib (602×383 pt).
Rectangle {
    id: root

    implicitWidth: 602
    implicitHeight: 383
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string extensionName: "Name"
    property string reasonText: "Reason"
    property string confirmationText: "Confirmation"
    property string cancelLabel: "Cancel"
    property string enableLabel: "Enable"

    signal cancelled()
    signal enabledConfirmed()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color divCol: Theme.dark ? "#424242" : "#e2e2e2"
    readonly property color btnFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"

    Text {
        x: 20; y: 20; width: 562; height: 17
        text: root.extensionName
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 45; width: 562; height: 17
        text: root.reasonText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 71; width: 562; height: 17
        text: root.confirmationText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Horizontal divider (x=43, y=94.5, w=517, h=1)
    Rectangle {
        x: 43; y: 94.5; width: 517; height: 1
        color: root.divCol
    }

    // Cancel button (x=20, y=343, w=66, h=24, r=6)
    Rectangle {
        x: 20; y: 343; width: 66; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Enable button (x=517, y=339, w=65, h=24, r=6)
    Rectangle {
        x: 517; y: 339; width: 65; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.enableLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.enabledConfirmed()
        }
    }
}
