// macOS 27.3 System Settings ▸ Accessibility ▸ Switch Control ▸ Add Switch Type sheet.
// Pixel-matched against macOS 27.3 SwitchControl-view-303x122 (303×122 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 303
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight

    property int selectedType: -1 // 0 = External Switch, 1 = Other Switch

    signal canceled()
    signal accepted(int switchType)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#dedddd" : "#272727"
    readonly property color btnTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color radioFill: dark ? "#393838" : "#e6e6e6"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component RadioRow: Item {
        id: radioItem
        property int idx: 0
        property string label: ""
        x: 20
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.selectedType === radioItem.idx ? Theme.accent.bg : root.radioFill

            Rectangle {
                visible: root.selectedType === radioItem.idx
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: "#ffffff"
            }
        }

        Text {
            x: 22.5
            y: 0
            text: radioItem.label
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedType = radioItem.idx
        }
    }

    RadioRow { y: 20; idx: 0; label: "External Switch" }
    RadioRow { y: 42; idx: 1; label: "Other Switch" }

    // Cancel (x:162.5 y:78 w:66 h:24)
    Rectangle {
        x: 162.5
        y: 78
        width: 66
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // OK (x:240.5 y:78 w:42.5 h:24)
    Rectangle {
        x: 240.5
        y: 78
        width: 42.5
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.selectedType)
        }
    }
}
