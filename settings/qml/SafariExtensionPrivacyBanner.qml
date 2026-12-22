// SafariExtensionPrivacyBanner.qml — macOS 27.3 Safari Extension Permission Migration banner
// Nib: Safari.framework/AppExtensionPermissionMigrationBanner.nib (1094x60)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 1094
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string extensionName: "Extension"
    property string title: "Extension Privacy"

    signal allowClicked()
    signal askEachWebsiteClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 66; y: 14; width: 484
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 66; y: 30; width: 780
        text: root.matchNib
              ? "You can adjust the permissions for \u201C%@\u201D in Website Settings or reset them now."
              : "You can adjust the permissions for \u201C" + root.extensionName + "\u201D in Website Settings or reset them now."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }

    Rectangle {
        x: 861; y: 18; width: 56.5; height: 24; radius: 6
        color: allowMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Allow"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: allowMa
            anchors.fill: parent
            onClicked: root.allowClicked()
        }
    }

    Rectangle {
        x: 925.5; y: 18; width: 152.5; height: 24; radius: 6
        color: askMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Ask for Each Website"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: askMa
            anchors.fill: parent
            onClicked: root.askEachWebsiteClicked()
        }
    }
}
