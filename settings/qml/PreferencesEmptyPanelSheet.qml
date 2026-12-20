// AppKit Empty Preferences Panel Sheet (macOS 27.3 NSPreferences-win-600x400)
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnColor: dark ? "#3b3a3a" : "#efefef"
    readonly property color fgColor: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color promptColor: dark ? "#686868" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 159.5
        text: root.emptyPrompt
        color: root.promptColor
        font.family: Theme.uiFont
        font.pixelSize: 18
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

    // Apply button (x=358, y=356, w=66, h=24, r=6)
    Rectangle {
        x: 358; y: 356; width: 66; height: 24; radius: 6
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

    // Cancel button (x=436, y=356, w=66, h=24, r=6)
    Rectangle {
        x: 436; y: 356; width: 66; height: 24; radius: 6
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

    // OK button (x=514, y=356, w=66, h=24, r=6)
    Rectangle {
        x: 514; y: 356; width: 66; height: 24; radius: 6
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
