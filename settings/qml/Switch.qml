import QtQuick
import QtQuick.Effects
import Ambrosia
import Settings

// A switch, 36 × 16: on, the track takes the accent color and the knob (a
// 20 × 12 capsule, 2 in from the track's edge) slides to the right. It says
// it was toggled; whoever owns the setting sets `checked`.
Item {
    id: control

    property bool checked
    // A pane's own switch, by its name at the top (Wi-Fi, Bluetooth): 44 × 20.
    property bool large: false
    // Slides when it changes; off while what it shows is still being read.
    property bool animated: true
    property string accessibleLabel: ""
    signal toggled()

    implicitWidth: large ? Look.switchLargeWidth : Look.switchWidth
    implicitHeight: large ? Look.switchLargeHeight : Look.switchHeight
    opacity: enabled ? 1 : 0.45
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: accessibleLabel || (parent && parent.parent && parent.parent.label ? String(parent.parent.label) : qsTr("Switch"))
    Accessible.checkable: true
    Accessible.checked: checked
    Keys.onSpacePressed: toggled()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toggled(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } toggled(); }

    Rectangle {
        visible: control.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: height / 2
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
        anchors.fill: parent
        radius: height / 2
        // Dim to neutral gray when the window is inactive or dimmed under a sheet, as on macOS.
        color: !control.checked ? Look.switchOff : control.inactiveAccent ? Look.switchInactive : Look.accentBlue
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast ? (Look.dark ? "#9e9c9a" : "#48484a") : (Look.dark ? "#636160" : "#a8a8ac")
        Behavior on color { enabled: control.animated && !Theme.reduceMotion; ColorAnimation { duration: Theme.fade.fast } }

        // macOS Accessibility ▸ Differentiate without color: subtle | (on) and ○ (off) track glyphs.
        Rectangle {
            visible: Theme.differentiateWithoutColor && control.checked
            x: Math.round((control.width - (control.large ? Look.switchLargeKnob : Look.switchKnob) - 1.5) / 2)
            anchors.verticalCenter: parent.verticalCenter
            width: 1.5
            height: control.large ? 8 : 6
            radius: 0.75
            color: Qt.rgba(1, 1, 1, 0.92)
        }
        Rectangle {
            visible: Theme.differentiateWithoutColor && !control.checked
            x: control.width - Math.round((control.width - (control.large ? Look.switchLargeKnob : Look.switchKnob) - 1.5) / 2) - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: control.large ? 7 : 5.5
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 1.2
            border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.62) : Qt.rgba(0, 0, 0, 0.45)
        }
    }
    Rectangle {
        y: 1.5
        x: control.checked ? control.width - width - 1.5 : 1.5
        width: control.large ? Look.switchLargeKnob : Look.switchKnob
        height: control.height - 3
        radius: height / 2
        color: Look.knob
        Behavior on x { enabled: control.animated && !Theme.reduceMotion; NumberAnimation { duration: Theme.spring.snappy.duration; easing.type: Easing.OutCubic } }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.18
            shadowBlur: 0.2
            shadowVerticalOffset: 0.5
            blurMax: 4
        }
    }
    MouseArea { anchors.fill: parent; onClicked: control.toggled() }
}
