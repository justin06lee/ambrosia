// macOS 27.3 Golden Gate ColorSync Utility profile metadata tag pane (MetaTag-view-487x155).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 487
    implicitHeight: 155

    property bool isDark: Theme.dark
    property string sectionTitle: "Profile Metadata"
    property string metadataText: ""

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 40
        y: 40
        text: root.sectionTitle
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 12 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 40
        y: 63
        width: 407
        height: 52
        color: root.isDark ? "#1e1e1e" : "#ffffff"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            readOnly: true
            wrapMode: TextEdit.Wrap
            text: root.metadataText
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }
    }
}
