import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal editRequested()
    signal cancelled()
    signal doneRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    width: 226
    height: 251
    implicitWidth: 226
    implicitHeight: 251

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Image grid / preview container (9, 8, 208x204)
    Item {
        x: 9
        y: 8
        width: 208
        height: 204
    }

    // Edit button (13, 218, 48x24)
    Rectangle {
        x: 13
        y: 218
        width: 48
        height: 24
        radius: 6
        color: editMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Edit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: editMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.editRequested()
        }
    }

    // Cancel button (84, 218, 66x24)
    Rectangle {
        x: 84
        y: 218
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Done button (157, 218, 56x24)
    Rectangle {
        x: 157
        y: 218
        width: 56
        height: 24
        radius: 6
        color: doneMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneRequested()
        }
    }
}
