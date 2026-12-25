// macOS 27.3 Utility About Box sheet (AUAboutBox, 261x178).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 261
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string appName: "AirPort Utility"
    property string copyrightLine1: "Copyright © 2001–2012 Apple Inc."
    property string copyrightLine2: "All rights reserved."

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 93
        text: root.appName
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 14 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 139
        text: root.copyrightLine1
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 152
        text: root.copyrightLine2
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }
}
