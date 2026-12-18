// RemindersQuickBarLocationButton.qml — macOS 26 Reminders quick bar "Add Location" picker button
// Nib: RemindersUI / TTRMQuickBarLocationPickerView-view-132x22 (132x22)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 132
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string labelText: "Add Location"
    signal clicked()

    color: mouseArea.pressed
           ? (isDark ? "#2a2a2a" : "#e8e8e8")
           : (isDark ? "#1e1e1e" : "#f6f6f6")

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1.5
        y: 3.5
        text: root.labelText
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 12
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
