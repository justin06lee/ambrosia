// GraphEditorEmptyInspectorPane.qml — macOS 26 Graph Editor Not Applicable inspector placeholder
// Nib: QuartzComposer.framework/GFGraphEditorInspector-win-300x532 (300x532)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 532
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string placeholderText: "Not Applicable"

    Text {
        x: 101.5; y: 258; width: 97; height: 16
        text: root.placeholderText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: Theme.dark ? "#fafafa" : "#060606"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
