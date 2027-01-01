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
    property var matchModes: [{ text: qsTr("all"), value: "all" }, { text: qsTr("any"), value: "any" }]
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

    Row {
        anchors.left: parent.left
        y: 8
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Include reminders matching")
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        PopupButton {
            id: matchPop
            objectName: "smartMatchPopup"
            width: 69
            height: 24
            radius: 7
            dark: root.dark
            fillColor: root.ctrlFill
            pressedColor: root.ctrlPressed
            inkColor: root.ctrlInk
            accessibleLabel: qsTr("Match mode")
            items: root.matchModes
            current: root.matchModes[root.matchIndex] ? root.matchModes[root.matchIndex].value : "all"
            onChosenIndex: (idx, val) => {
                if (!root.embedded)
                    root.matchIndex = idx;
                root.matchModeChanged(String(val || "all"));
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("of the following filters:")
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
    }
}
