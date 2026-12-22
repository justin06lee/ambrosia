import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string captionText: ""

    implicitWidth: 62
    implicitHeight: 63
    width: implicitWidth
    height: implicitHeight
    clip: true

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color textPrimary: root.dark ? "#e3e3e3" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: -1
        y: 40
        width: root.width + 2
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: Text.AlignVCenter
            text: root.captionText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
            onTextEdited: root.captionText = text
        }
    }
}
