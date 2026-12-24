import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 428
    implicitHeight: 87
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20.5
        text: "This is not your primary iCloud account."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 41.5
        text: "Only your primary account can use iCloud for Safari, Photos, Documents,"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 55.5
        text: "Keychain,  or Find My Mac."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }
}
