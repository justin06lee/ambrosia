import QtQuick
import Ambrosia

// Messages.app Accounts Preferences container & privacy footer (CKPrefsAccounts, 600x530).
// Pixel-matched against macOS 26 Messages.app (CKPrefsAccounts.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 600
    implicitHeight: 530
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    default property alias content: host.data

    signal privacyClicked()
    signal helpClicked()

    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Item {
        id: host
        x: 20
        y: 12
        width: 560
        height: 468
    }

    Rectangle {
        x: 255.5
        y: 495
        width: 278.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "About iMessage and FaceTime & Privacy\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.privacyClicked() }
    }

    Rectangle {
        x: 546
        y: 495
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
