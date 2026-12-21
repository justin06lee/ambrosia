import QtQuick
import Ambrosia

// Wireless Diagnostics connection working as expected pane (WDNoProblem, 446x306).
// Pixel-matched against macOS 27.3 Golden Gate Wireless Diagnostics.app (WDNoProblem.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int choice: 0  // 0 = Monitor my Wi-Fi connection, 1 = Continue to summary

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dedddd" : "#272727"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 18
        y: 20
        width: 410
        text: "Your Wi-Fi connection appears to be working as expected."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 18
        y: 60
        width: 410
        wrapMode: Text.WordWrap
        text: "If you are experiencing problems maintaining connectivity, you can\nchoose to monitor your Wi-Fi connection for problems."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Text {
        x: 18
        y: 104
        width: 410
        wrapMode: Text.WordWrap
        text: "Alternatively, continue to the summary to see any problems\ndetected in your wireless environment."
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Item {
        x: 40
        y: 206.5
        width: 240
        height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.choice === 0 ? root.checkActiveFill : root.checkFill
            Rectangle { visible: root.choice === 0; x: 5; y: 5; width: 6; height: 6; radius: 3; color: root.checkGlyph }
        }
        Text { x: 22; y: 0; text: "Monitor my Wi-Fi connection"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.choice = 0 }
    }

    Item {
        x: 40
        y: 241.5
        width: 240
        height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.choice === 1 ? root.checkActiveFill : root.checkFill
            Rectangle { visible: root.choice === 1; x: 5; y: 5; width: 6; height: 6; radius: 3; color: root.checkGlyph }
        }
        Text { x: 22; y: 0; text: "Continue to summary"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.choice = 1 }
    }
}
