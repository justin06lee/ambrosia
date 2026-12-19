// macOS 26 iCloud Status action buttons bar (CloudStatusViewController-view-268x111).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 268
    implicitHeight: 111

    property bool isDark: Theme.dark
    property string learnMoreLabel: "Learn More"
    property string getStorageLabel: "Get More Storage"
    signal learnMoreClicked()
    signal getStorageClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 16; y: 75; width: 92.5; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: root.learnMoreLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreClicked()
        }
    }

    Rectangle {
        x: 116.5; y: 75; width: 131.5; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: root.getStorageLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.getStorageClicked()
        }
    }
}
