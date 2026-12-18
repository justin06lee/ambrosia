import QtQuick
import Ambrosia

// macOS 26 Device Sync Footer Bar — pixel-matched to DeviceFooterViewController-view-792x60 (792x60pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string cancelText: "Cancel"
    property string okText: "OK"
    signal cancelled()
    signal accepted()

    width: 792
    height: 60
    implicitWidth: 792
    implicitHeight: 60
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        id: cancelBtn
        x: 603
        y: 18
        width: 80
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.cancelText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        id: okBtn
        x: 691
        y: 18
        width: 80
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.okText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
