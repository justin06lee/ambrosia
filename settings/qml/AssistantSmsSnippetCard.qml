// macOS 27.3 Golden Gate Assistant Messages snippet card (MSUISMSViewController-view-300x91).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 91

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string recipientsText: "Recipients"
    property string messageText: "Message"
    signal snippetClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 16.5; y: 13.5; width: parent.width - 33
        elide: Text.ElideRight
        text: root.recipientsText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20; y: 44.5; width: 245.5
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.snippetClicked()
    }
}
