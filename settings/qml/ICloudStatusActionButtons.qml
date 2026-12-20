// macOS 27.3 iCloud Status action buttons bar (Finder.app / CloudStatusViewController.nib, 268x111).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 268
    implicitHeight: 111
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string title: "server_status_title"
    property string subtitle: "server_status_subtitle"
    property string learnMoreLabel: "Learn More"
    property string getStorageLabel: "Get More Storage"
    signal learnMoreClicked()
    signal getStorageClicked()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color textInk: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 16
        y: 16
        height: 19
        verticalAlignment: Text.AlignVCenter
        visible: root.title.length > 0
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.textInk
        renderType: Text.QtRendering
    }

    Text {
        x: 16
        y: 37
        height: 16
        verticalAlignment: Text.AlignVCenter
        visible: root.subtitle.length > 0
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 16; y: 75; width: 92.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.learnMoreLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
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
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.getStorageLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.getStorageClicked()
        }
    }
}
