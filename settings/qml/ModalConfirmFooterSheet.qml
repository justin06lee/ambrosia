// ModalConfirmFooterSheet — macOS 26 ModalViewController-view-555x634
// Standard modal confirmation container with bottom-right Cancel and OK buttons.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 555
    implicitHeight: 634
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 363; y: 590; width: 80; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 455; y: 590; width: 80; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
