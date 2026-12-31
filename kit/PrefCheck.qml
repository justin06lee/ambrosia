import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Ambrosia

// A checkbox in a Settings window (PreferencesWindow.qml), measured from
// macOS 27's Finder Settings: a 16 box with rounded corners (14 for the
// small ones beside a glyph), then its label 8.5 to the right in 13.
// Checked, the box takes the accent color and a white check; in a window
// that isn't in front it is gray with a pale check. It says it was toggled;
// whoever owns the setting sets `checked`.
Item {
    id: control

    property bool checked
    property string text
    property real box: 16
    // Its words' size: 13, or a small control's 11.
    property real size: 13
    property real gap: size < 13 ? 4 : 6
    property real labelOffset: 0.5
    // The room its words have, where they must end somewhere (0: all they
    // take): words too long for it stand closer, letter by letter, as
    // AppKit tightens a label before it cuts one short (to 0.65 a letter).
    property real room: 0
    signal toggled()

    property bool dark: Theme.dark
    property color offFill: dark ? "#41403d" : "#e9e9e9"
    property color accent: Theme.accentName === "blue" ? (dark ? "#127eff" : "#0078fa") : Theme.accent.bg
    property color checkInk: Theme.accent.fg
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    property bool front: {
        const w = Window.window;
        if (!w || (w.looksActive === undefined && !w.visible)) return true;
        return w.looksActive !== undefined ? w.looksActive : w.active;
    }

    implicitWidth: box + (text === "" ? 0 : gap + label.implicitWidth)
    implicitHeight: box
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
        anchors.fill: boxRect
        anchors.margins: -3
        radius: control.box * 0.28 + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (control.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, control.dark ? 0.55 : 0.42)
    }

    Rectangle {
        id: boxRect
        anchors.left: parent.left
        width: control.box
        height: control.box
        radius: control.box * 0.28
        color: control.checked && control.front && control.enabled ? control.accent
             : control.checked ? (control.dark ? "#545250" : "#d8d8d8")
             : control.offFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast ? (control.dark ? "#9e9c9a" : "#48484a") : (control.dark ? "#636160" : "#a8a8ac")

        Shape {
            anchors.centerIn: parent
            width: 16
            height: 16
            scale: control.box / 16
            visible: control.checked
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: !control.enabled ? (control.dark ? "#b6b5b4" : "#717171")
                    : control.front ? control.checkInk
                    : control.dark ? "#e1e1e1" : "#ffffff"
                strokeWidth: 2.15
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M4.2 8.4l2.6 2.7 5-6.2" }
            }
        }
    }
    TextMetrics {
        id: plain
        font.family: Theme.uiFont
        font.pixelSize: control.size
        font.weight: 400
        font.variableAxes: Theme.axesFor(control.size, control.dark)
        text: control.text
    }
    Text {
        id: label
        anchors.left: boxRect.right
        anchors.leftMargin: control.gap
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: control.labelOffset
        horizontalAlignment: Text.AlignLeft
        text: control.text
        color: control.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: control.size
        font.weight: 400
        font.variableAxes: Theme.axesFor(control.size, control.dark)
        font.letterSpacing: Theme.hasArabicScript(control.text) ? 0 : (control.room > 0 && plain.advanceWidth > control.room ? -Math.min(0.65, (plain.advanceWidth - control.room) / Math.max(1, control.text.length)) : 0)
        renderType: Text.NativeRendering
    }
    MouseArea { anchors.fill: parent; onClicked: control.toggled() }
}
