import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// Shared macOS 27.3 scroll bar for Font Book views: always-visible 11 pt
// capsule track & thumb when Theme.scrollBars === "always", or a thin
// 6 pt overlay thumb while scrolling in "auto" / "whenScrolling".
Controls.ScrollBar {
    id: bar

    readonly property bool alwaysVisible: Theme.scrollBars === "always"
    policy: alwaysVisible ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AsNeeded
    minimumSize: alwaysVisible ? Math.min(1, 37 / Math.max(1, height - 6)) : 0.04
    padding: 3
    topPadding: 3
    bottomPadding: 3
    visible: size > 0 && size < 0.999
    contentItem: Rectangle {
        implicitWidth: bar.alwaysVisible ? 11 : Theme.size.scrollbar.thin
        implicitHeight: bar.alwaysVisible ? 11 : Theme.size.scrollbar.thin
        radius: Math.min(width, height) / 2
        color: bar.alwaysVisible ? (Theme.dark ? "#aaa9a9" : "#858585") : Theme.color.label.tertiary
        opacity: bar.alwaysVisible ? (bar.size < 0.999 ? 1 : 0) : (bar.active && bar.size < 1 ? 1 : 0)
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
    }
    background: Rectangle {
        visible: bar.alwaysVisible && bar.size < 0.999
        x: bar.leftPadding
        y: bar.topPadding
        width: 11
        height: Math.max(0, bar.height - bar.topPadding - bar.bottomPadding)
        radius: 5.5
        color: Theme.dark ? "#32312f" : "#f5f5f5"
    }
}
