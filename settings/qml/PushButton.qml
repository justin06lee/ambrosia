import QtQuick
import Ambrosia
import Settings

// A push button (Display Settings…, System Report…): its title on a
// rounded face of the control color, 24 tall; a sheet's default one (Done)
// in the accent, at least 64 wide, and as wide as the Cancel beside it.
Rectangle {
    id: button

    property string text
    property bool primary: false
    property bool onWindow: false
    property real minimumWidth: 0
    signal clicked()

    readonly property bool windowActive: {
        const w = button.Window.window;
        if (!w || (w.looksActive === undefined && !w.visible)) return true;
        return w.looksActive !== undefined ? Boolean(w.looksActive) : Boolean(w.active);
    }
    readonly property bool primaryActive: primary && windowActive && !(!enabled && Boolean(button.Window.window?.underSheet))

    implicitWidth: Math.max(primary ? 64 : 0, minimumWidth, label.implicitWidth + 24)
    implicitHeight: Look.popupHeight
    radius: Look.pushRadius
    color: !enabled ? Look.faceDisabled
         : primaryActive ? (tap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                         : (tap.pressed ? Look.facePressed : (onWindow ? Look.windowFace : Look.face))
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: primary
        ? (Look.dark ? "#ffffff" : "#1c1c1e")
        : (Theme.increaseContrast ? (Look.dark ? "#8e8c8a" : "#636366") : (Look.dark ? "#5a5856" : "#b8b8bc"))
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } clicked(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } clicked(); }

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: button.radius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (Look.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }


    Label {
        id: label
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 0.5
        text: button.text
        font.weight: 450
        color: !button.enabled ? Look.inkDisabled : button.primaryActive ? Theme.accent.fg : Theme.color.label.primary
    }
    MouseArea {
        anchors.fill: parent
        id: tap
        onClicked: button.clicked()
    }
}
