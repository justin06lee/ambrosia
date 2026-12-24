// macOS 27.3 Account Safari Credential sheet — pixel-matched to AccountsUI's
// ACUICredentialPromptViewController.nib (405×319 pt) in Dark & Light.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 405
    implicitHeight: 319
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    signal cancelRequested()
    signal openSafariRequested()

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#e5e5e5" : "#262626"
    readonly property color btnBg: dk ? "#3b3a3a" : "#efefef"

    Rectangle { anchors.fill: parent; color: root.bg }

    // Cancel (192.5, 275, 90x24, r=6)
    Rectangle {
        x: 192.5; y: 275; width: 90; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    // Open Safari (289.5, 275, 95.5x24, r=6)
    Rectangle {
        x: 289.5; y: 275; width: 95.5; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Open Safari"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openSafariRequested() }
    }
}
