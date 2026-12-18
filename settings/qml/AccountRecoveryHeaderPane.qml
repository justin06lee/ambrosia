// AccountRecoveryHeaderPane.qml — macOS 26 Apple Account recovery contacts section header pane
// Nib: AOSUI / AOSUIAccountContactsTopContentViewController-view-480x75 (480x75)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string title: "Account Recovery"
    property string detailText: "The detail text of the content view"

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 20
        y: 21.5
        text: root.title
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 20
        y: 44.5
        text: root.detailText
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        x: 20
        y: 73.5
        width: 440
        height: 1
        color: root.isDark ? "#393939" : "#dddddd"
    }
}
