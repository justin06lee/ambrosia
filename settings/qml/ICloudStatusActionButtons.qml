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
    property string title: ""
    property string subtitle: ""
    property string learnMoreLabel: "Learn More"
    property string getStorageLabel: "Get More Storage"
    signal learnMoreClicked()
    signal getStorageClicked()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#dfdfdf" : "#232323"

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
        font.letterSpacing: Theme.trackingFor(15)
        color: root.textInk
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
        font.letterSpacing: Theme.trackingFor(13)
        color: root.textInk
    }

    Rectangle {
        x: 16; y: 75; width: 92.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.learnMoreLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.btnInk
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
            font.letterSpacing: Theme.trackingFor(13)
            color: root.btnInk
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.getStorageClicked()
        }
    }
}
