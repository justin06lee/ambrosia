import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string actionLabel: "<DNL>"

    signal actionTriggered()

    implicitWidth: 486
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: root.dark ? "#474545" : "#dadada"
    readonly property color btnText: root.dark ? "#e3e3e3" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 393.5
        y: 222
        width: 66.5
        height: 24
        radius: 6
        color: actArea.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: root.actionLabel
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            id: actArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.actionTriggered()
        }
    }
}
