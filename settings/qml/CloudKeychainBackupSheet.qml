import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/MMKeychainBackupDialog.nib (560x135).
Item {
    id: root
    implicitWidth: 560
    implicitHeight: 135
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Label"
    property string subtitleText: "Label"
    property string leftActionText: "<DNL>"
    property string secondaryActionText: "<DNL>"
    property string primaryActionText: "<<DNL>>"
    signal leftClicked()
    signal secondaryClicked()
    signal primaryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 93; y: 20; width: 447; height: 16
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 93; y: 44; width: 447; height: 14
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 93; y: 91; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.leftActionText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.leftClicked() }
    }

    Rectangle {
        x: 375; y: 91; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.secondaryActionText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondaryClicked() }
    }

    Rectangle {
        x: 457; y: 91; width: 83; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.primaryActionText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.primaryClicked() }
    }
}
