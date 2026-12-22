import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string bookmarkName: ""

    signal cancelled()
    signal inserted()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 430
    implicitHeight: 96

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 18; y: 24; width: 108; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Bookmark Name:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }

    Rectangle {
        x: 130.5; y: 19; width: 280.5; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.bookmarkName; onTextEdited: root.bookmarkName = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
    }

    Rectangle {
        x: 266; y: 52; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 344; y: 52; width: 66; height: 24; radius: 6
        color: insMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Insert"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: insMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.inserted() }
    }
}
