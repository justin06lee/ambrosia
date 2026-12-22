import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string dateText: "Date Text"

    signal cancelled()
    signal restored()
    signal previousRequested()
    signal nextRequested()

    implicitWidth: 887
    implicitHeight: 307
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color trackFill: root.dark ? "#1c1c1c" : "#f5f5f5"
    readonly property color dateColor: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 416
        y: 39
        width: 36
        height: 108
        color: root.trackFill

        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 36
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previousRequested()
        }

        MouseArea {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 36
            cursorShape: Qt.PointingHandCursor
            onClicked: root.nextRequested()
        }
    }

    Rectangle {
        x: 151
        y: 244
        width: 228
        height: 31
        color: root.trackFill

        MouseArea {
            x: 0
            y: 0
            width: 96
            height: parent.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }

        MouseArea {
            x: 132
            y: 0
            width: 96
            height: parent.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.restored()
        }
    }

    Text {
        x: 417
        y: 112
        width: 454
        text: root.dateText
        color: root.dateColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        elide: Text.ElideRight
    }
}
