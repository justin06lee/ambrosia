// AccountRecoveryHeaderPane.qml — macOS 27.3 Apple Account recovery contacts section header pane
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
    property alias dark: root.isDark
    property string title: "Account Recovery"
    property string detailText: "The detail text of the content view"

    color: isDark ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 21.5
        text: root.title
        color: root.isDark ? "#dad9d9" : "#515151"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 44.5
        text: root.detailText
        color: root.isDark ? "#dad9d9" : "#515151"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 73.5
        width: 440
        height: 1
        color: root.isDark ? "#474646" : "#eaeaea"
    }
}
