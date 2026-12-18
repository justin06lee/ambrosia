// KerberosPasswordPolicyPopover.qml — macOS 26 Kerberos SSO interactive password policy popover
// Nib: AppSSOKerberos.framework/KerberosPasswordPolicyPopoverInteractive-view-182x76 (182x76)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 182
    implicitHeight: 76
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool meetsAll: false
    property bool meetsMinLength: false
    property int minLength: 8

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color neutralDot: "#e1e1e1"
    readonly property color metDot: Theme.dark ? "#30d158" : "#28cd41"

    Rectangle {
        x: 22.5; y: 23.5; width: 9; height: 9; radius: 4.5
        color: root.meetsAll ? root.metDot : root.neutralDot
    }
    Text {
        x: 42.5; y: 21; height: 15
        text: "Meets all requirements"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 23; y: 43; width: 10; height: 10; radius: 5
        color: root.meetsMinLength ? root.metDot : root.neutralDot
    }
    Text {
        x: 44; y: 40.5; height: 15
        text: "At least " + root.minLength + " characters"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
}
