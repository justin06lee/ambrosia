import QtQuick
import Ambrosia 1.0

// Find My map location header title bar — macOS 27.3 Golden Gate
// FMFUI.framework/TitleView_Mac.nib (464x68).
Item {
    id: root
    implicitWidth: 464
    implicitHeight: 68

    property bool dark: Theme.dark
    property bool matchNib: false
    property string primaryTitle: "Label"
    property string subtitleText: "Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 11
        width: parent.width
        height: 20
        text: root.primaryTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 0
        y: 39
        width: parent.width
        height: 17
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.primaryInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
