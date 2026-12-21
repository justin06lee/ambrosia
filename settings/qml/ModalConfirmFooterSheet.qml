// ModalConfirmFooterSheet — macOS 27.3 Golden Gate AMPSharing/SharingPrefsExtension ModalViewController.nib (555x634)
// Standard modal confirmation container with bottom-right Cancel and OK buttons.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 555
    implicitHeight: 634
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 363; y: 590; width: 80; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 455; y: 590; width: 80; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
