import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int selectedMode: 0
    property var modeLabels: [
        "Create a new network",
        "Add to an existing network",
        "Replace an existing device",
        "Restore previous settings"
    ]
    property string noteLine1: "<NO LOC>"
    property string noteLine2: "<NO LOC>"

    implicitWidth: 636
    implicitHeight: 141
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color radioOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: root.dark ? "#e3e2e2" : "#212121"
    readonly property color textPrimary: root.dark ? "#e3e3e3" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Repeater {
        model: root.modeLabels

        Item {
            required property int index
            required property string modelData

            x: 212
            y: 7.5 + index * 23
            width: 404
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.selectedMode === index ? root.radioOnFill : root.radioOffFill

                Rectangle {
                    visible: root.selectedMode === index
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: -0.5
                text: modelData
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectedMode = index
            }
        }
    }

    Text {
        x: 17
        y: 113
        width: 602
        horizontalAlignment: Text.AlignHCenter
        text: root.noteLine1
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }

    Text {
        x: 17
        y: 127
        width: 602
        horizontalAlignment: Text.AlignHCenter
        text: root.noteLine2
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }
}
