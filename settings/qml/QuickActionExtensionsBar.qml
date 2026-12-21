// QuickActionExtensionsBar.qml — Quick Actions empty bar with Configure in Extensions Settings button (macOS 27.3)
// Reference: macOS 27.3 NSQuickActionTouchBarNoItemsView.nib (434x24)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 434
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string labelText: "Configure in:"
    property string buttonLabel: "Extensions Settings"

    signal configureClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#b4b4b4" : "#5c5c5c"
    readonly property color buttonBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color buttonText: dark ? "#e5e5e5" : "#262626"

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
