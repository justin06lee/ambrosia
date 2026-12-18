// Screenshot Save Location Strip (macOS 26 LocationViewController-view-1011x30)
// 1011x30 pt 6-button save destination strip: Desktop, Documents, Clipboard, Preview, Mail, Messages.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 1011
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string selectedLocation: ""
    readonly property var locations: ["Desktop", "Documents", "Clipboard", "Preview", "Mail", "Messages"]

    signal locationSelected(string name)

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color pillColor: dark ? "#303030" : "#e3e3e3"
    readonly property color activePillColor: dark ? "#4a4a4a" : "#c7c7c7"
    readonly property color fgColor: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Repeater {
        model: root.locations
        Rectangle {
            required property int index
            required property string modelData
            x: 8 + index * 158
            y: 3
            width: 150
            height: 24
            radius: 5
            color: root.selectedLocation === modelData ? root.activePillColor : root.pillColor

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0
                text: modelData
                color: root.fgColor
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: Font.Normal
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.selectedLocation = modelData
                    root.locationSelected(modelData)
                }
            }
        }
    }
}
