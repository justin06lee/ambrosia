// Storage Management Files Table Header (macOS 26 SPInfoExtensionViewController-view-656x67)
// 656x67 pt Storage detail file browser header: Name | Kind | Last Accessed | Size.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 656
    implicitHeight: 67
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string sortColumn: "name"

    signal columnClicked(string column)

    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: dark ? "#383838" : "#e5e5e5"
    readonly property color notchCapColor: dark ? "#3a3a3a" : "#ebebeb"
    readonly property color notchColor: dark ? "#424242" : "#e5e5e5"
    readonly property color hdrTextColor: dark ? "#ffffff" : "#272727"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header bottom separator (y=27, h=1)
    Rectangle {
        x: 0; y: 27; width: parent.width; height: 1
        color: root.sepColor
    }

    // Subtle 0.5pt dark shadow row directly beneath header separator (y=28..28.5)
    Rectangle {
        visible: root.dark
        x: 0; y: 28; width: parent.width; height: 0.5
        color: "#2e2e2e"
    }

    // Header column dividers at x = 348, 460.5, 573 (y=6..22)
    Repeater {
        model: [348.0, 460.5, 573.0]
        Item {
            required property real modelData
            x: modelData; y: 6; width: 1; height: 16
            Rectangle { x: 0; y: 0; width: 1; height: 0.5; color: root.notchCapColor }
            Rectangle { x: 0; y: 0.5; width: 1; height: 15; color: root.notchColor }
            Rectangle { x: 0; y: 15.5; width: 1; height: 0.5; color: root.notchCapColor }
        }
    }

    Text {
        x: 10.5; y: 7.5
        text: "Name"
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.sortColumn = "name"; root.columnClicked("name") }
        }
    }

    Text {
        x: 353.5; y: 7.5
        text: "Kind"
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.sortColumn = "kind"; root.columnClicked("kind") }
        }
    }

    Text {
        x: 466; y: 7.5
        text: "Last Accessed"
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.sortColumn = "accessed"; root.columnClicked("accessed") }
        }
    }

    Text {
        x: 623.5; y: 7.5
        text: "Size"
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.sortColumn = "size"; root.columnClicked("size") }
        }
    }
}
