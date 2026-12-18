// DirectoryUtilitySummarySheet.qml — Open Directory summary sheet with Open Directory Utility and Done buttons
// Reference: macOS 26 ODCSummaryView-win-523x233 (523x233)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 523
    implicitHeight: 233
    width: implicitWidth
    height: implicitHeight

    property string utilityButtonText: "Open Directory Utility..."
    property string doneButtonText: "Done"

    signal openUtilityClicked()
    signal doneClicked()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color buttonBg: dark ? "#303030" : "#e3e3e3"
    readonly property color buttonText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20
        y: 190
        width: 164.5
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: root.utilityButtonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.openUtilityClicked()
        }
    }

    Rectangle {
        x: 419
        y: 190
        width: 84
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: root.doneButtonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
