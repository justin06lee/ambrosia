// AirPortInternetAlertPopover.qml — macOS 27.3 Golden Gate AirPort Utility Internet Connection status popover
// Nib: AirPort Utility.app/AUSmallSummaryViewControllerFancy-view-216x152 (216x152)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 216
    implicitHeight: 152
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string heading: "Internet Connection"
    property string body: "Your AirPort base station does not have a valid IP address. Make sure your AirPort base station is connected to your broadband modem or local network, verify your settings, and try again. If you still can't connect, contact your Internet service provider."
    signal tellMeMoreClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
