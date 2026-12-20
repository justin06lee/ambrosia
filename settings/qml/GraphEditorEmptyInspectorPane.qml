// GraphEditorEmptyInspectorPane.qml — macOS 27.3 Graph Editor Not Applicable inspector placeholder
// Nib: QuartzComposer.framework/GFGraphEditorInspector.nib (300×532)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 532
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string placeholderText: "Not Applicable"

    Text {
        x: 101.5; y: 258; width: 97; height: 16
        text: root.placeholderText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#222222"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
