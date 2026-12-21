import QtQuick
import Ambrosia

// Wireless Diagnostics Dropped Connection pane (WDDropDetected, 446x306).
// Pixel-matched against macOS 27.3 Wireless Diagnostics.app (WDDropDetected.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string headingText: "Dropped connection detected on October 5, 2012-2014 at 1:12 PM."
    property int selectedAction: 1 // 0=Monitor my Wi-Fi connection, 1=Continue to summary

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 20; y: 20; width: 385
        text: root.headingText
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 20; y: 71; width: 406
        text: "Continue to the summary to see any problems detected in your wireless environment."
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
    }

    Text {
        x: 20; y: 115; width: 385
        text: "Alternatively, you can continue to monitor your Wi-Fi connection for problems."
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
    }

    Item {
        x: 40; y: 206.5; width: 250; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.selectedAction === 0 ? root.radioOnFill : root.radioOffFill
            Rectangle { visible: root.selectedAction === 0; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Monitor my Wi-Fi connection"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.selectedAction = 0 }
    }

    Item {
        x: 40; y: 241.5; width: 250; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.selectedAction === 1 ? root.radioOnFill : root.radioOffFill
            Rectangle { visible: root.selectedAction === 1; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Continue to summary"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.selectedAction = 1 }
    }
}
