// Screenshot Save Location Strip (macOS 27.3 LocationViewController-view-1011x30)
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color pillColor: dark ? "#353333" : "#ebebeb"
    readonly property color activePillColor: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color fgColor: dark ? "#e0e0e0" : "#242424"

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
