// LoginUI Password Policy Popover (macOS 26 LUIPasswordPolicyPopover-view-281x56)
// 281x56 pt password requirements header popover used during login/account setup.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 281
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string headingText: "Password requirements:"

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fgColor: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 44.5
        y: 20.5
        text: root.headingText
        color: root.fgColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }
}
