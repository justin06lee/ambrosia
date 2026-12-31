// Storage Management Files Table Header (macOS 27.3 SPInfoExtensionViewController-view-656x67)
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
    property bool embedded: false
    property string sortColumn: "name"
    property bool ascending: true

    signal columnClicked(string column)

    readonly property color bgColor: embedded ? "transparent" : (dark ? "#1e1e1e" : "#ffffff")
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

    // Subtle 0.5pt sub-rule directly beneath header separator (y=28..28.5)
    Rectangle {
        x: 0; y: 28; width: parent.width; height: 0.5
        color: root.dark ? "#2e2e2e" : "#e5e5e5"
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
        anchors.left: parent.left; anchors.leftMargin: 10.5; y: 7.5
        text: root.embedded && root.sortColumn === "name" ? (qsTr("Name") + " " + (root.ascending ? "▴" : "▾")) : qsTr("Name")
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            objectName: "storageSortNameBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.embedded) {
                    if (root.sortColumn === "name") root.ascending = !root.ascending;
                    else { root.sortColumn = "name"; root.ascending = true; }
                }
                root.columnClicked("name");
            }
        }
    }

    Text {
        visible: !root.embedded
        anchors.left: parent.left; anchors.leftMargin: 353.5; y: 7.5
        text: qsTr("Kind")
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.embedded) root.sortColumn = "kind";
                root.columnClicked("kind");
            }
        }
    }

    Text {
        visible: !root.embedded
        anchors.left: parent.left; anchors.leftMargin: 466; y: 7.5
        text: qsTr("Last Accessed")
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.embedded) root.sortColumn = "accessed";
                root.columnClicked("accessed");
            }
        }
    }

    Text {
        x: root.embedded ? (root.width - implicitWidth - 14) : 623.5; y: 7.5
        text: root.embedded && root.sortColumn === "size" ? (qsTr("Size") + " " + (root.ascending ? "▴" : "▾")) : qsTr("Size")
        color: root.hdrTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        MouseArea {
            objectName: "storageSortSizeBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.embedded) {
                    if (root.sortColumn === "size") root.ascending = !root.ascending;
                    else { root.sortColumn = "size"; root.ascending = false; }
                }
                root.columnClicked("size");
            }
        }
    }
}
