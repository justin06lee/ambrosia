// DictationMicrophoneAlertSheet.qml — Dictation microphone required alert sheet
// Reference: macOS 26 IntroAlertMicError-win-567x133 (567x134)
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

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color buttonBg: dark ? "#303030" : "#e3e3e3"
    readonly property color buttonText: dark ? "#dfdfdf" : "#232323"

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
