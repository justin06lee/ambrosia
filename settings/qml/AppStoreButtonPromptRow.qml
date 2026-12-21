import QtQuick
import Ambrosia

// App Store settings prompt row with action button & subtitle, pixel-matched to
// macOS 27.3 App Store.app's SettingsButtonPrompt.nib (480×69 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string promptText: "Sign in to manage your App Store settings."
    property string buttonText: "Sign In"
    property string subtitleText: "Subtitle"
    signal actionClicked()

    implicitWidth: 480
    implicitHeight: 69
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color subInk: dark ? "#8e8e8e" : "#707070"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Main 13pt prompt (0, 17, 395×16)
    Text {
        x: 0; y: 17; width: 395; height: 16
        text: root.promptText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Action button (409.5, 13, 65.5×24, r=7)
    Rectangle {
        x: 409.5; y: 13; width: 65.5; height: 24; radius: 7
        color: btnMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: root.buttonText
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { id: btnMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionClicked() }
    }

    // Secondary 11pt subtitle (0, 55, 480×14)
    Text {
        x: 0; y: 55; width: 480; height: 14
        text: root.subtitleText
        color: root.subInk
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
}
