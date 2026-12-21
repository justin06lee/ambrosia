// RemindersQuickBarLocationButton.qml — macOS 27.3 Reminders quick bar "Add Location" picker button
// Nib: RemindersUICore / TTRMQuickBarLocationPickerView-view-132x22 (132x22)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 132
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string labelText: "Add Location"
    signal clicked()

    color: mouseArea.pressed
           ? (dark ? "#353434" : "#f0f0f0")
           : (dark ? "#242222" : "#ffffff")

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1.5
        y: 3.5
        text: root.labelText
        color: root.dark ? "#dad9d9" : "#515151"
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
