import QtQuick
import Ambrosia

// Shared macOS Progress Panel, pixel-matched to macOS 27.3
// AppKit.framework NSProgressPanel.nib (332×88 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 332
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: ""
    property real progress: 0.0

    signal cancelClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Text {
        x: 20; y: 20; width: 292; height: 16
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20; y: 52; width: 218; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true
        Accessible.role: Accessible.ProgressBar
        Accessible.name: root.statusText || "Progress"
        Accessible.description: Math.round(Math.max(0, Math.min(1, root.progress)) * 100) + "%"

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            height: 8; radius: 4
            color: root.progress > 0 ? Theme.accent.bg : "#aaaaaa"
        }
    }

    Rectangle {
        id: cancelBtn
        x: 246; y: 44; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Cancel"
        Keys.onSpacePressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.cancelClicked(); event.accepted = true; }
        Rectangle { visible: cancelBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: cancelBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
