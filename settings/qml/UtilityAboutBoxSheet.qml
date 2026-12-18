// macOS 26 Utility About Box sheet (AUAboutBox-win-261x178).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 261
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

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
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 139
        text: root.copyrightLine1
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 152
        text: root.copyrightLine2
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
