// macOS 27.3 Golden Gate Automator New Calendar name row — pixel-matched to
// NewCalendar main.nib (402x39) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 402
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string calendarName: ""
    property string placeholderText: "Calendar name"

    signal calendarNameEdited(string name)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 13.5
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 51
        y: 8
        width: 342
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        Text {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            visible: root.calendarName.length === 0
            text: root.placeholderText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#adadad" : "#8a8a8a"
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.calendarName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#262626"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.calendarName = text
                root.calendarNameEdited(text)
            }
        }
    }
}
