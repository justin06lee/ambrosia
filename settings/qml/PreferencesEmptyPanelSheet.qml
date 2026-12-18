// AppKit Empty Preferences Panel Sheet (macOS 26 NSPreferences-win-600x400)
// 600x400 pt standard AppKit NSPreferences container with placeholder prompt,
// circular Help button, and Apply / Cancel / OK action buttons.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 600
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string emptyPrompt: "Select a button first!"

    signal helpClicked()
    signal applyClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnColor: dark ? "#303030" : "#e3e3e3"
    readonly property color fgColor: dark ? "#dfdfdf" : "#232323"
    readonly property color promptColor: "#686868"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 158
        text: root.emptyPrompt
        color: root.promptColor
        font.family: Theme.uiFont
        font.pixelSize: 20
        font.weight: Font.Bold
    }

    // Bottom-left Help button (x=20, y=356, 24x24 circle)
    Rectangle {
        x: 20; y: 356; width: 24; height: 24; radius: 12
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Apply button (x=358, y=356, w=66, h=24, r=5)
    Rectangle {
        x: 358; y: 356; width: 66; height: 24; radius: 5
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Apply"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyClicked()
        }
    }

    // Cancel button (x=436, y=356, w=66, h=24, r=5)
    Rectangle {
        x: 436; y: 356; width: 66; height: 24; radius: 5
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // OK button (x=514, y=356, w=66, h=24, r=5)
    Rectangle {
        x: 514; y: 356; width: 66; height: 24; radius: 5
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
