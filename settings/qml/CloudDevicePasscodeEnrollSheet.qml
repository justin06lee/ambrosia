import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreCDPUI.framework/CDPEnrollView.nib (512x316).
Item {
    id: root
    implicitWidth: 512
    implicitHeight: 316
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "<DNL>Your iCloud data is protected by your iPhone passcode"
    property string subtitleText: "<DNL>To access your iCloud data, enter the passcode for %@<DNL>To access your iCloud data, enter the passcode for %@"
    property string passcode: ""
    property string errorText: "CODE ERROR - DNL"
    property string secondaryActionText: "<DNL>"
    property string primaryActionText: "<DNL>"
    signal secondaryClicked()
    signal primaryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkError: "#ff2600"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 54; y: 0; width: 404; height: 58
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 24
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 28
        horizontalAlignment: Text.AlignHCenter
    }

    Text {
        x: 28; y: 68; width: 456; height: 36
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 15
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 17
        horizontalAlignment: Text.AlignHCenter
    }

    Rectangle {
        x: 127.5; y: 127; width: 257; height: 24; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passcode
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.passcode = text
        }
    }

    Text {
        x: 0; y: 170; width: 120; height: 14
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 162.5; y: 286; width: 88; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.secondaryActionText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondaryClicked() }
    }

    Rectangle {
        x: 261.5; y: 286; width: 88; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.primaryActionText; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.primaryClicked() }
    }
}
