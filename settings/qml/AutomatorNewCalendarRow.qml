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

    property bool dark: Theme.dark
    property bool dk: dark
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
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 51
        y: 8
        width: 342
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        Text {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            visible: root.calendarName.length === 0
            text: root.placeholderText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#9e9e9e" : "#777777"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.calendarName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: {
                root.calendarName = text
                root.calendarNameEdited(text)
            }
        }
    }
}
