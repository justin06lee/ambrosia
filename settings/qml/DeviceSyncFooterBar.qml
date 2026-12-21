import QtQuick
import Ambrosia

// macOS 27.3 Device Sync Footer Bar — pixel-matched to DeviceFooterViewController.nib (792×60 pt)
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
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        id: cancelBtn
        x: 603
        y: 18
        width: 80
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.cancelText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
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
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.okText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
