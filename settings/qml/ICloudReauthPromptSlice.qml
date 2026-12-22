// ICloudReauthPromptSlice.qml — macOS 27.3 iCloud Account Re-authentication prompt slice
// Nib: iCloudSwiftUIPlugin.bundle/iCloudAccountReauthSlice.nib (428x107)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 428
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: "Enter your password to continue using iCloud."
    property string subtitleText: matchNib
                                  ? "Verify the Apple Account password for %@."
                                  : "Verify your cloud account password to resume syncing."

    signal enterPasswordClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 18; y: 20; width: 392
        horizontalAlignment: Text.AlignHCenter
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 18; y: 41; width: 392
        horizontalAlignment: Text.AlignHCenter
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Rectangle {
        x: 159; y: 63; width: 110; height: 20; radius: 5.5
        color: pwMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Enter Password\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.controlTextColor
        }
        MouseArea {
            id: pwMa
            anchors.fill: parent
            onClicked: root.enterPasswordClicked()
        }
    }
}
