import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// Scrollbar for Preview's inspector and panes: shows a 10 pt translucent pill
// thumb when Theme.scrollBars !== "whenScrolling" (matching macOS 27.3
// Preview's inspector scroller) or a thin 6 pt overlay thumb while scrolling.
Controls.ScrollBar {
    id: bar

    property bool inspectorOverlay: false
    readonly property bool alwaysShown: Theme.scrollBars !== "whenScrolling"

    policy: alwaysShown ? Controls.ScrollBar.AsNeeded : Controls.ScrollBar.AsNeeded
    padding: 3
    topPadding: inspectorOverlay ? 3.0 : 3
    bottomPadding: inspectorOverlay ? 3.5 : 3
    rightPadding: 3
    contentItem: Rectangle {
        implicitWidth: (bar.inspectorOverlay && bar.alwaysShown) ? 10 : Theme.size.scrollbar.thin
        implicitHeight: Theme.size.scrollbar.thin
        radius: Math.min(width, height) / 2
        color: (bar.inspectorOverlay && bar.alwaysShown)
            ? (Theme.dark ? "#80ffffff" : "#9b000000")
            : Theme.color.label.tertiary
        // Nothing to scroll, no thumb (the pointer over it would show one).
        opacity: bar.size < 0.999 && (bar.alwaysShown || bar.active) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
    }
    background: Rectangle {
        visible: bar.inspectorOverlay && bar.alwaysShown && bar.size < 0.999
        implicitWidth: 10
        x: bar.width - width - bar.rightPadding
        y: bar.topPadding
        width: 10
        height: Math.max(0, bar.height - bar.topPadding - bar.bottomPadding)
        radius: 5
        color: Theme.dark ? "#45ffffff" : "#4a000000"
    }
}
