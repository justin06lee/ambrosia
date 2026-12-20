// KeychainKeyPreviewHeader — macOS 27.3 Golden Gate KeyPreview-view-829x140
// Keychain Access key item preview header displaying Name, Kind, and Usage metadata rows.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string itemName: ""
    property string itemKind: ""
    property string itemUsage: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 90; y: 10
        text: "Name:" + (root.itemName ? " " + root.itemName : "")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#e5e5e5" : "#242424"
    }

    Text {
        x: 90; y: 29
        text: "Kind:" + (root.itemKind ? " " + root.itemKind : "")
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#d5d5d5" : "#424242"
    }

    Text {
        x: 90; y: 45.5
        text: "Usage:" + (root.itemUsage ? " " + root.itemUsage : "")
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dark ? "#d5d5d5" : "#424242"
    }
}
