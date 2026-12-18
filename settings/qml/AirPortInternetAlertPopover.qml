// AirPortInternetAlertPopover.qml — macOS 26 AirPort Utility Internet Connection status popover
// Nib: AirPort Utility.app/AUSmallSummaryViewControllerFancy-view-216x152 (216x152)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 216
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: "Internet Connection"
    property string body: "Your AirPort base station does not have a valid IP address. Make sure your AirPort base station is connected to your broadband modem or local network, verify your settings, and try again. If you still can't connect, contact your Internet service provider."
    signal tellMeMoreClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 12; y: 0; width: 192; height: 17
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 12; y: 23; width: 196; height: 91
        text: root.body
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
        font.letterSpacing: -0.25
        lineHeight: 1.07
        color: root.labelInk
        wrapMode: Text.WordWrap
        verticalAlignment: Text.AlignTop
    }

    Rectangle {
        x: 113; y: 125; width: 95; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Tell Me More"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.tellMeMoreClicked()
        }
    }
}
