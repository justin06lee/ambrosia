// Preview Print Preview Action Footer (macOS 27.3 PVPrintPreviewView-view-400x31)
// 400x31 pt right-aligned Cancel and Print footer bar.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 400
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal cancelClicked()
    signal printClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnColor: dark ? "#353333" : "#ebebeb"
    readonly property color fgColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 219; y: 3.5; width: 82; height: 24; radius: 6
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 309; y: 3.5; width: 82; height: 24; radius: 6
        color: root.btnColor

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Print"
            color: root.fgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.printClicked()
        }
    }
}
