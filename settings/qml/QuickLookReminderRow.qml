// macOS 26 Quick Look Reminder preview row (QLReminderView-view-354x50).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 354
    implicitHeight: 50

    property bool isDark: Theme.dark
    property string title: "Reminders Title"
    property string dueDate: "Due Date"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 34.5
        y: 12.5
        width: parent.width - 44
        elide: Text.ElideRight
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 34.5
        y: 29
        width: parent.width - 44
        elide: Text.ElideRight
        text: root.dueDate
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }
}
