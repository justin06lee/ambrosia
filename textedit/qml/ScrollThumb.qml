import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// A scroll bar matching macOS 27.3 TextEdit: thin overlay thumb by default,
// or classic 17 pt track + 11 pt pill when `alwaysShow` is enabled.
Controls.ScrollBar {
    id: bar

    property color ink: Theme.color.label.tertiary
    property bool alwaysShow: false
    property bool paperDark: Theme.dark
    policy: alwaysShow ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AsNeeded
    padding: 3
    implicitWidth: orientation === Qt.Vertical ? (alwaysShow ? 17 : Theme.size.scrollbar.thin + 6) : 0
    implicitHeight: orientation === Qt.Horizontal ? (alwaysShow ? 17 : Theme.size.scrollbar.thin + 6) : 0
    contentItem: Rectangle {
        implicitWidth: bar.alwaysShow ? 11 : Theme.size.scrollbar.thin
        implicitHeight: bar.alwaysShow ? 11 : Theme.size.scrollbar.thin
        radius: Math.min(width, height) / 2
        color: bar.alwaysShow ? (bar.paperDark ? "#2c2a28" : "#e9e8e6") : bar.ink
        // Nothing to scroll, no thumb (unless classic alwaysShow gutter is on).
        opacity: bar.alwaysShow ? 1 : (bar.active && bar.size < 1 ? 1 : 0)
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
    }
    background: Rectangle {
        visible: bar.alwaysShow
        color: bar.paperDark ? "#1f1c1a" : "#f3f2f0"
    }
}
