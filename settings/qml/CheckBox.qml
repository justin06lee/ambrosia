import QtQuick
import Ambrosia
import Settings

// A checkbox, 16 square with 4 corners, then its label 6 to the right
// (Sound's Mute): checked, the box takes the accent color and a white
// check. It says it was toggled; whoever owns the setting sets `checked`.
Item {
    id: control

    property bool checked
    property string text
    signal toggled()

    implicitWidth: Look.check + 5 + label.implicitWidth
    implicitHeight: Look.check
    opacity: enabled ? 1 : 0.45
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked
    Keys.onSpacePressed: toggled()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toggled(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toggled(); }

    Rectangle {
        visible: control.activeFocus
        x: -3
        y: -3
        width: Look.check + 6
        height: Look.check + 6
        radius: Look.checkRadius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (Look.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }

    readonly property bool windowActive: {
        const w = control.Window.window;
        if (!w || (w.looksActive === undefined && !w.visible)) return true;
        return w.looksActive !== undefined ? Boolean(w.looksActive) : Boolean(w.active);
    }
    readonly property bool inactiveAccent: !windowActive || (!control.enabled && Boolean(control.Window.window?.underSheet))

    Rectangle {
        width: Look.check
        height: Look.check
        radius: Look.checkRadius
        color: !control.checked ? Look.track : control.inactiveAccent ? Look.switchInactive : Look.accentBlue
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.35))
            : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.fast } }
        Glyph {
            anchors.centerIn: parent
            visible: control.checked
            name: "check"
            size: 13.5
            color: Theme.accent.fg
        }
    }
    Label {
        id: label
        x: Look.check + 5
        anchors.verticalCenter: parent.verticalCenter
        text: control.text
    }
    MouseArea { anchors.fill: parent; onClicked: control.toggled() }
}
