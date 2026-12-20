// macOS 27.3 Calendar Custom Alarm popover (AlarmCustom-win-202x164).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 202
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    default property alias content: bodySlot.data
    signal cancelClicked()
    signal okClicked()

    Item {
        id: bodySlot
        x: 17
        y: 14
        width: 168
        height: 116
    }

    // Cancel small push button: x=17..101 (w=84), y=138..158 (h=20), r=5
    Rectangle {
        id: cancelBtn
        x: 17
        y: 138
        width: 84
        height: 20
        radius: 5
        color: cancelMa.pressed
            ? (root.dark ? "#4a4949" : "#dcdcdc")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // OK small push button: x=101..185 (w=84), y=138..158 (h=20), r=5
    Rectangle {
        id: okBtn
        x: 101
        y: 138
        width: 84
        height: 20
        radius: 5
        color: okMa.pressed
            ? (root.dark ? "#4a4949" : "#dcdcdc")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
