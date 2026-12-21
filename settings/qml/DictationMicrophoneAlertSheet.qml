// DictationMicrophoneAlertSheet.qml — Dictation microphone required alert sheet
// Reference: macOS 27.3 IntroAlertMicError.nib (567×134 pt)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 567
    implicitHeight: 134
    width: implicitWidth
    height: implicitHeight

    property string titleText: "To use Dictation, you need to select a microphone or connect an external microphone."
    property string subtitleText: "You can configure your microphone in Dictation preferences."

    signal dontAskAgainClicked()
    signal notNowClicked()
    signal preferencesClicked()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonBg: dark ? "#353333" : "#ebebeb"
    readonly property color buttonText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 107
        y: 18
        width: 416
        wrapMode: Text.WordWrap
        lineHeight: 1.15
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
    }

    Text {
        x: 107
        y: 57
        width: 420
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }

    Rectangle {
        x: 107
        y: 90
        width: 120.5
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Don’t Ask Again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dontAskAgainClicked()
        }
    }

    Rectangle {
        x: 286.5
        y: 90
        width: 83
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Not Now"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.notNowClicked()
        }
    }

    Rectangle {
        x: 381.5
        y: 90
        width: 165.5
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Dictation Preferences..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.preferencesClicked()
        }
    }
}
