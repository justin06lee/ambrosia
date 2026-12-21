import QtQuick
import Ambrosia

// Contacts card merge status banner, pixel-matched to macOS 27.3
// Contacts.app's ABCardMergeBannerView.nib (360×20 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string labelText: "Label"

    implicitWidth: 360
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Text {
        anchors.fill: parent
        text: root.labelText
        color: root.dark ? "#fbfbfb" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
