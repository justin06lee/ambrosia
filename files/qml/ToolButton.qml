import QtQuick
import Ambrosia

// A glyph button inside a toolbar capsule.
Item {
    id: button

    property string glyph
    property string label: ""
    property real glyphSize: Finder.toolbarGlyph
    property bool enabled_: true
    property bool selected: false
    property real pillWidth: Finder.segmentPillWidth
    signal clicked()

    implicitWidth: Finder.segment
    implicitHeight: Finder.control
    activeFocusOnTab: enabled_
    Accessible.role: Accessible.Button
    Accessible.name: label !== "" ? label : glyph
    Keys.onSpacePressed: if (enabled_) button.clicked()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled_) button.clicked(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled_) button.clicked(); }

    Rectangle {
        visible: button.activeFocus
        anchors.centerIn: parent
        width: button.pillWidth + 2
        height: Finder.segmentPill + 2
        radius: height / 2
        color: "transparent"
        border.width: 2.5
        border.color: Qt.alpha(Theme.accent.bg, 0.65)
    }

    Rectangle {
        anchors.centerIn: parent
        width: button.pillWidth
        height: Finder.segmentPill
        radius: height / 2
        color: Finder.segmentSelected
        visible: button.selected
    }
    Rectangle {
        anchors.centerIn: parent
        width: button.pillWidth
        height: Finder.segmentPill
        radius: height / 2
        color: Theme.color.fill.tertiary
        visible: tap.pressed && button.enabled_
    }
    Glyph {
        anchors.centerIn: parent
        name: button.glyph
        size: button.glyphSize
        color: button.enabled_ ? Theme.color.label.primary : Theme.color.label.tertiary
        transform: Scale {
            origin.x: button.glyphSize / 2
            xScale: button.LayoutMirroring.enabled && (button.glyph === "back" || button.glyph === "forward") ? -1 : 1
        }
    }
    TapHandler {
        id: tap
        enabled: button.enabled_
        onTapped: button.clicked()
    }
}
