// WalletNotificationsSheet.qml — macOS 26 Wallet notification authorization sheet
// Nib: PassKitUI.framework/PKUserNotificationAuthorizationExplanationViewController-view-400x500 (400x500)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: "Get Updates\nfrom Wallet"
    property string body: "Receive notifications about the cards, keys, and passes you have in Wallet."
    signal notNowClicked()
    signal turnOnClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 38; y: 230; width: 324; height: 66
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        lineHeight: 1.0
    }

    Text {
        x: 38; y: 311; width: 324; height: 32
        text: root.body
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 121; y: 446; width: 76.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Not Now"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.notNowClicked()
        }
    }

    Rectangle {
        x: 217.5; y: 446; width: 152.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Turn On Notifications"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.turnOnClicked()
        }
    }
}
