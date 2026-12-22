// ScreenTimeDailyLimitSheet.qml — macOS 27.3 Screen Time Custom Daily Time Limit sheet
// Storyboard: ScreenTimePreferencesExtension.appex/AppLimits.storyboardc:NSViewController-GYY-lv-fiU (310x316)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 310
    implicitHeight: 316
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    readonly property var dayNames: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 18; y: 20
        text: "Daily time limit:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.labelColor
    }

    Repeater {
        model: root.dayNames
        Text {
            x: 20
            y: 44 + index * 32
            text: modelData
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }
    }

    Rectangle {
        x: 108; y: 272; width: 85; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 205; y: 272; width: 85; height: 24; radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
