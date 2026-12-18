// FileVaultRecoveryKeyView.qml — macOS 26 Setup Assistant FileVault Recovery Key sheet
// Nib: Setup Assistant.app/iCloudEnableFDEWriteDownRecoveryKeyView-view-694x220 (694x220)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 694
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string recoveryKey: "XXXX-XXXX-XXXX-XXXX-XXXX"

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"

    Text {
        x: 0; y: 20; width: 694; height: 18
        text: "Would you like to enable FileVault on your Mac?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        x: 0; y: 63; width: 694; height: 24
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
        x: 0; y: 127; width: 694; height: 16
        text: "Write down your FileVault Recovery Key and keep it in a safe place. Apple cannot recover a lost code."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
