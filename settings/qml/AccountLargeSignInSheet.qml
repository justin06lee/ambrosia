import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKLargeSignInPromptViewController.nib (640x536).
Item {
    id: root
    implicitWidth: 640
    implicitHeight: 536
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headingText: "Label"
    property string subheadingText: "Label"
    property string emailText: ""
    property string passwordText: ""
    property string centerLinkText: "Button"
    property string footerLeftText: "Button"
    signal centerLinkClicked()
    signal footerLeftClicked()
    signal backClicked()
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkPlaceholder: dark ? "#9a9a9a" : "#797979"
    readonly property color fieldBg: dark ? "#1e1e1e" : "#f2f2f2"
    readonly property color footerBg: dark ? "#282828" : "#f0f0f0"
    readonly property color footerBtnFill: dark ? "#383838" : "#dedede"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 86; y: 116; width: 468; height: 16
        text: root.headingText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 86; y: 148; width: 468; height: 16
        text: root.subheadingText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 221; y: 196; width: 198; height: 16
        color: root.fieldBg
        Text {
            visible: root.emailText.length === 0
            x: 2; y: 0; width: parent.width - 4; height: parent.height
            text: "example@icloud.com"
            color: root.inkPlaceholder
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 2; anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.emailText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.emailText = text
        }
    }

    Rectangle {
        x: 221; y: 232; width: 198; height: 16
        color: root.fieldBg
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 2; anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.passwordText = text
        }
    }

    Item {
        x: 295; y: 270; width: 50; height: 15
        Text {
            anchors.fill: parent; text: root.centerLinkText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.centerLinkClicked() }
    }

    Rectangle {
        x: 0; y: 476; width: 640; height: 60
        color: root.footerBg

        Item {
            x: 30; y: 22; width: 53; height: 16
            Text {
                anchors.fill: parent; text: root.footerLeftText; color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.footerLeftClicked() }
        }

        Rectangle {
            x: 451; y: 18; width: 78.5; height: 24; radius: 6
            color: root.footerBtnFill
            Text {
                anchors.fill: parent; text: "Back"; color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.backClicked() }
        }

        Rectangle {
            x: 541.5; y: 18; width: 78.5; height: 24; radius: 6
            color: root.footerBtnFill
            Text {
                anchors.fill: parent; text: "Continue"; color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
        }
    }
}
