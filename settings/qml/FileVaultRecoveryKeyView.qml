// FileVaultRecoveryKeyView.qml — macOS 27.3 Setup Assistant FileVault Recovery Key sheet
// Nib: Setup Assistant.app/iCloudEnableFDEWriteDownRecoveryKeyView.nib (694×220)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 694
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string recoveryKey: "XXXX-XXXX-XXXX-XXXX-XXXX"

    readonly property color labelInk: dark ? "#e5e5e5" : "#222222"

    Text {
        x: 0; y: 20; width: 694; height: 16
        text: "Would you like to enable FileVault on your Mac?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        x: 0; y: 61; width: 694; height: 28
        text: root.recoveryKey
        readOnly: true
        selectByMouse: true
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.letterSpacing: -0.6
        font.weight: Font.Normal
        color: root.labelInk
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
    }

    Text {
        x: 0; y: 126; width: 694; height: 16
        text: "Write down your FileVault Recovery Key and keep it in a safe place. Apple cannot recover a lost code."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
