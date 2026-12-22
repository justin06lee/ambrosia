// VoiceOverPortablePrefsSheet.qml — macOS 27.3 VoiceOver Portable Preferences confirmation alert
// Nib: ScreenReaderUIServer.app/SCRUIPortablePreference.nib (454x143)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 454
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string messageText: root.matchNib
                                 ? "Label changed programmatically"
                                 : "A VoiceOver portable preferences drive was detected. Do you want to use the preferences on this drive?"

    signal alwaysUseClicked()
    signal noClicked()
    signal yesClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 98; y: 20; width: 339
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Rectangle {
        x: 16; y: 100; width: 93.5; height: 24; radius: 6
        color: alwaysMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Always Use"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: alwaysMa
            anchors.fill: parent
            onClicked: root.alwaysUseClicked()
        }
    }

    Rectangle {
        x: 254; y: 100; width: 84; height: 24; radius: 6
        color: noMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "No"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: noMa
            anchors.fill: parent
            onClicked: root.noClicked()
        }
    }

    Rectangle {
        x: 350; y: 100; width: 84; height: 24; radius: 6
        color: yesMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Yes"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: yesMa
            anchors.fill: parent
            onClicked: root.yesClicked()
        }
    }
}
