import QtQuick
import Ambrosia

// QuickTime Player About panel, pixel-matched to macOS 27.3
// QuickTime Player.app's MGAboutPanel.nib (284×142 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string versionText: "<< do not localize >>"
    property string copyrightText: "<< do not localize >>"

    implicitWidth: 284
    implicitHeight: 142
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color ink: dark ? "#fbfbfb" : "#242424"

    // 10pt version line (53, 88, 178×13)
    Text {
        x: 53; y: 88; width: 178; height: 13
        text: root.versionText
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 10
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // 11pt copyright line (18, 109, 248×14)
    Text {
        x: 18; y: 109; width: 248; height: 14
        text: root.copyrightText
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
