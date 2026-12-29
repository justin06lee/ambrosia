import QtQuick
import Ambrosia

// Reminders Custom Smart List filter editor pane, pixel-matched to macOS 27.3's
// TTRMListDetailFilterEditorViewController.storyboardc (450×138 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool embedded: false
    property alias menuOpen: matchPop.menuOpen
    property var matchModes: ["all", "any"]
    property int matchIndex: 0

    signal matchModeChanged(string mode)

    implicitWidth: 450
    implicitHeight: embedded ? 36 : 138
    width: implicitWidth
    height: implicitHeight
    color: embedded ? "transparent" : (dark ? "#242222" : "#ffffff")

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 0
        y: 12.5
        text: "Include reminders matching"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    PopupButton {
        id: matchPop
        objectName: "smartMatchPopup"
        x: 176.5
        y: 8
        width: 69
        height: 24
        radius: 7
        dark: root.dark
        fillColor: root.ctrlFill
        pressedColor: root.ctrlPressed
        inkColor: root.ctrlInk
        accessibleLabel: "Match mode"
        items: root.matchModes
        current: root.matchModes[root.matchIndex] || "all"
        onChosenIndex: (idx, val) => {
            if (!root.embedded)
                root.matchIndex = idx;
            root.matchModeChanged(String(val || "all"));
        }
    }

    Text {
        x: 253.5
        y: 12.5
        text: "of the following filters:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }
}
