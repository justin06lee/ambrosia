import QtQuick
import QtQuick.Window
import Ambrosia

// One of a set of choices in a Settings window (PreferencesWindow.qml),
// measured from macOS 27's Preview Settings: a 16 disc, then its label 6.5
// to the right in 13. Chosen, the disc takes the accent color and a white
// dot; in a window that isn't in front it is gray with a pale dot. It says
// it was picked; whoever owns the setting sets `chosen`.
Item {
    id: control

    property bool chosen
    property string text
    signal picked()

    property bool dark: Theme.dark
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    property bool front: {
        const w = Window.window;
        if (!w || (w.looksActive === undefined && !w.visible)) return true;
        return w.looksActive !== undefined ? w.looksActive : w.active;
    }

    implicitWidth: 16 + 6.5 + label.implicitWidth
    implicitHeight: 16
    opacity: enabled ? 1 : 0.45
    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: chosen
    Keys.onSpacePressed: picked()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } picked(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } picked(); }

    Rectangle {
        visible: control.activeFocus
        anchors.fill: disc
        anchors.margins: -3
        radius: 11
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (control.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, control.dark ? 0.55 : 0.42)
    }

    Rectangle {
        id: disc
        anchors.left: parent.left
        width: 16
        height: 16
        radius: 8
        color: control.chosen && control.front ? (control.dark ? "#127eff" : "#0078fa")
             : control.chosen ? (control.dark ? "#545250" : "#d8d8d8")
             : control.dark ? "#464443" : "#e3e3e3"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast ? (control.dark ? "#9e9c9a" : "#48484a") : (control.dark ? "#636160" : "#a8a8ac")
        Rectangle {
            anchors.centerIn: parent
            visible: control.chosen
            width: 5
            height: 5
            radius: 2.5
            color: control.front ? Theme.accent.fg : control.dark ? "#e6e6e6" : "#ffffff"
        }
    }
    Text {
        id: label
        anchors.left: disc.right
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        horizontalAlignment: Text.AlignLeft
        text: control.text
        color: control.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }
    MouseArea { anchors.fill: parent; onClicked: control.picked() }
}
