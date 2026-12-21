// TimeMachineLatestBackupRow.qml — Time Machine latest backup status and continue footer
// Reference: macOS 27.3 TimeMachineBackupView (480x109)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 109
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string headingText: "Latest Backup:"
    property string backupDateText: ""
    property string continueLabel: "Continue"
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color secondaryColor: dark ? "#a8a8a8" : "#666666"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#434141" : "#dcdcdc"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 94
        y: 22
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Text {
        visible: root.backupDateText.length > 0
        x: 192
        y: 22
        width: 268
        elide: Text.ElideRight
        text: root.backupDateText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryColor
    }

    Rectangle {
        x: 377
        y: 65
        width: 83
        height: 24
        radius: 6
        color: contArea.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.continueLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: contArea
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
