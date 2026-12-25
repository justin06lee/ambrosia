// macOS 27.3 Quick Look Reminder preview row (QLReminderView.nib, 354x50).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 354
    implicitHeight: 50

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string title: "Reminders Title"
    property string dueDate: "Due Date"
    property bool completed: true
    property color ringColor: "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 10
        y: 13.5
        width: 16
        height: 16
        radius: 8
        color: "transparent"
        border.width: 1
        border.color: root.ringColor

        Rectangle {
            visible: root.completed
            anchors.centerIn: parent
            width: 10
            height: 10
            radius: 5
            color: root.ringColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.completed = !root.completed
        }
    }

    Text {
        x: 34.5
        y: 12.5
        width: parent.width - 44
        elide: Text.ElideRight
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 34.5
        y: 29
        width: parent.width - 44
        elide: Text.ElideRight
        text: root.dueDate
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#dad9d9" : "#515151"
        renderType: Text.NativeRendering
    }
}
