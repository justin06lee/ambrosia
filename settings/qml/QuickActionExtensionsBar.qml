// QuickActionExtensionsBar.qml — Quick Actions empty bar with Configure in Extensions Settings button
// Reference: macOS 26 NSQuickActionTouchBarNoItemsView-view-434x20 (434x24)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 434
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property string labelText: "Configure in:"
    property string buttonLabel: "Extensions Settings"

    signal configureClicked()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color buttonBg: dark ? "#303030" : "#e3e3e3"
    readonly property color buttonText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.labelColor
    }

    Rectangle {
        x: 100
        y: 0
        width: 334
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            font.family: Theme.uiFont
            font.pixelSize: 15
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.configureClicked()
        }
    }
}
