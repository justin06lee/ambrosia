// KeychainKeyPreviewHeader — macOS 26 KeyPreview-view-829x140
// Keychain Access key item preview header displaying Name, Kind, and Usage metadata rows.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string itemName: ""
    property string itemKind: ""
    property string itemUsage: ""

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 90; y: 10
        text: "Name:" + (root.itemName ? " " + root.itemName : "")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Text {
        x: 90; y: 29
        text: "Kind:" + (root.itemKind ? " " + root.itemKind : "")
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
    }

    Text {
        x: 90; y: 45.5
        text: "Usage:" + (root.itemUsage ? " " + root.itemUsage : "")
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
    }
}
