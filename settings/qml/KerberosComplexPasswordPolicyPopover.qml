// KerberosComplexPasswordPolicyPopover.qml — macOS 27.3 Golden Gate Kerberos SSO complex password policy popover
// Nib: AppSSOKerberos.framework/KerberosPasswordPolicyPopoverInteractiveComplex-view-300x269 (300x269)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 269
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string passwordHistoryText: "passwordHistory"
    property string passwordAgeText: "passwordAge"
    property var statuses: [0, 0, 0, 0, 0, 0, 0, 0, 0] // 0 = neutral, 1 = met, -1 = unmet

    color: dark ? "#242222" : "#ffffff"

    readonly property color labelColor: dark ? "#e5e5e5" : "#242424"
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"

    function dotColor(idx) {
        var st = statuses && idx < statuses.length ? statuses[idx] : 0
        if (st > 0) return "#34c759"
        if (st < 0) return "#ff3b30"
        return "#e1e1e1"
    }

    Text {
        x: 20
        y: 21
        text: root.passwordHistoryText
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    Text {
        x: 20
        y: 39
        text: root.passwordAgeText
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    Rectangle {
        x: 20
        y: 55.5
        width: 260
        height: 1
        color: root.dividerColor
    }

    // Row 0: Meets all requirements
    Rectangle {
        x: 23; y: 64; width: 10; height: 10; radius: 5
        color: root.dotColor(0)
    }
    Text {
        x: 43; y: 62.5
        text: "Meets all requirements"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 1: At least 8 characters
    Rectangle {
        x: 23; y: 84; width: 10; height: 10; radius: 5
        color: root.dotColor(1)
    }
    Text {
        x: 43; y: 82.5
        text: "At least 8 characters"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 2: Doesn't contain any words in your display name or username
    Rectangle {
        x: 23; y: 110; width: 10; height: 10; radius: 5
        color: root.dotColor(2)
    }
    Text {
        x: 43; y: 102
        width: 240
        text: "Doesn't contain any words in your display\nname or username"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    // Row 3: Three of these requirements:
    Rectangle {
        x: 23; y: 136; width: 10; height: 10; radius: 5
        color: root.dotColor(3)
    }
    Text {
        x: 43; y: 134.5
        text: "Three of these requirements:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 4: Has uppercase letter (9x9 dot)
    Rectangle {
        x: 44.5; y: 156.5; width: 9; height: 9; radius: 4.5
        color: root.dotColor(4)
    }
    Text {
        x: 64.5; y: 154.5
        text: "Has uppercase letter"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 5: Has lowercase letter
    Rectangle {
        x: 45; y: 176; width: 10; height: 10; radius: 5
        color: root.dotColor(5)
    }
    Text {
        x: 65.5; y: 174.5
        text: "Has lowercase letter"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 6: Has a number
    Rectangle {
        x: 45; y: 196; width: 10; height: 10; radius: 5
        color: root.dotColor(6)
    }
    Text {
        x: 65.5; y: 194.5
        text: "Has a number"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 7: Has a special character
    Rectangle {
        x: 45; y: 216; width: 10; height: 10; radius: 5
        color: root.dotColor(7)
    }
    Text {
        x: 65.5; y: 214.5
        text: "Has a special character"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    // Row 8: Has a Unicode character
    Rectangle {
        x: 45; y: 236; width: 10; height: 10; radius: 5
        color: root.dotColor(8)
    }
    Text {
        x: 65.5; y: 234.5
        text: "Has a Unicode character"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }
}
