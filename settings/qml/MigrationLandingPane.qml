import QtQuick
import Ambrosia

// Migration Assistant Handoff target landing pane, pixel-matched to macOS 27.3
// Migration Assistant.app's HandoffTargetLandingPane.nib (480×272 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string bodyText: "<DNL>\n\nAll other apps will quit when you click Continue."

    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20; y: 20; width: 440; height: 60
        text: root.bodyText
        color: root.dark ? "#fbfbfb" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeight: 1.04
        renderType: Text.NativeRendering
    }
}
