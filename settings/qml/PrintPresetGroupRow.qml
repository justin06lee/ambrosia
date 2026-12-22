import QtQuick
import Ambrosia 1.0

// Print dialog preset group heading row — macOS 27.3 Golden Gate
// PrintingPrivate.framework/PrintingUI.bundle/PMPresetGroupItem.nib (414x16).
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 16

    property bool dark: Theme.dark
    property bool matchNib: false
    property string groupTitle: "Custom Presets"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: 414
        height: 16
        text: root.matchNib ? "<Preset Group>" : root.groupTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
