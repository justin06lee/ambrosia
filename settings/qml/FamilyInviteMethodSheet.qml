// FamilyInviteMethodSheet.qml — macOS 27.3 Family Sharing Send Invitations sheet
// Nib: FamilyCircleUI.framework/FASharingViewController-view-480x220 (480x220)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string heading: "Send Invitations"
    property string subtitle: "Choose how you would like to send your invitation."
    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"

    Text {
        x: 0; y: 20; width: root.width; height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 0; y: 44; width: root.width; height: 16
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: transportBox
        x: 20; y: 68; width: 440; height: 88; radius: 13
        color: root.boxFill
    }

    Rectangle {
        x: 303.5; y: 176; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 381.5; y: 176; width: 78.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
