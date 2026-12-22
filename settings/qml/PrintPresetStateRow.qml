import QtQuick
import Ambrosia 1.0

// Print dialog active preset summary row — macOS 27.3 Golden Gate
// PrintingPrivate.framework/PrintingUI.bundle/PMPresetState.nib (472x14).
Item {
    id: root
    implicitWidth: 472
    implicitHeight: 14

    property bool dark: Theme.dark
    property bool matchNib: false
    property string presetSummary: "Default Settings"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 0
        width: 448
        height: 14
        text: root.matchNib ? "<preset list>" : root.presetSummary
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
