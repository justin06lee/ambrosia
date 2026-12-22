// SafariPrivateRelayCard.qml — macOS 27.3 Safari Start Page iCloud Private Relay banner card
// Nib: Safari.framework/StartPagePrivateRelayInPrivateBrowsingCollectionViewItem.nib (1010x125)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 1010
    implicitHeight: 125
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string heading: "Improve Privacy with iCloud Private Relay"
    property string detail: "Hide your IP address and browsing activity in Safari."

    signal learnMoreClicked()
    signal turnOnClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 20; y: 24; width: 970
        horizontalAlignment: Text.AlignHCenter
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 20; y: 62; width: 970
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "<Do not localize>" : root.detail
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.labelColor
    }

    Rectangle {
        x: 372.5; y: 85; width: 103; height: 24; radius: 6
        color: learnMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Learn more\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: learnMa
            anchors.fill: parent
            onClicked: root.learnMoreClicked()
        }
    }

    Rectangle {
        x: 483.5; y: 85; width: 154; height: 24; radius: 6
        color: turnMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Turn On Private Relay"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: turnMa
            anchors.fill: parent
            onClicked: root.turnOnClicked()
        }
    }
}
