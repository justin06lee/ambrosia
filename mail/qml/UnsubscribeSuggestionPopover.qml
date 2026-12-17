import QtQuick
import Ambrosia

// Mail mailing-list Unsubscribe suggestion popover, pixel-matched to macOS 26
// Mail's MFListUnsubscribeSuggestionPopoverViewController.nib (308×88 pt).
Rectangle {
    id: root

    implicitWidth: 308
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string messageText: "This message is from a mailing list."
    property string ignoreLabel: "Ignore"
    property string unsubscribeLabel: "Unsubscribe"

    signal ignored()
    signal unsubscribed()

    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color btnInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"

    Text {
        x: 12; y: 12; width: 284; height: 17
        text: root.messageText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Ignore button (x=129, y=56, w=62.5, h=24, r=6)
    Rectangle {
        x: 129; y: 56; width: 62.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.ignoreLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ignored()
        }
    }

    // Unsubscribe button (x=199.5, y=56, w=100.5, h=24, r=6)
    Rectangle {
        x: 199.5; y: 56; width: 100.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.unsubscribeLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unsubscribed()
        }
    }
}
