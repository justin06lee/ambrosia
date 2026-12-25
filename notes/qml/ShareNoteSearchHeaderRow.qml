import QtQuick
import Ambrosia 1.0

// Notes Sharing Extension search header cell matched to macOS 27.3
// com.apple.Notes.SharingExtension.appex/ICSEMacSearchHeaderCellView.nib (300x62).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string sectionTitle: "Top Hits"

    implicitWidth: 300
    implicitHeight: 62
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkColor: dark ? "#ebebeb" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 11
        y: 7
        width: parent.width - 22
        height: 15
        text: root.matchNib ? "Do not localize" : root.sectionTitle
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.inkColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }
}
