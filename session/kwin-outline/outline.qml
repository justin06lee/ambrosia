import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.ambrosia.kwin as AmbrosiaKWin
import Ambrosia

// Where a window will land, shown while it is dragged to a screen's edge or
// corner: a crystal-clear macOS 26 Liquid Glass snap pane inset cleanly from
// the tile bounds, in place of KWin's own outline (the session's kwinrc names
// this file). KWin gives `outline`: the place (geometry), the room this window
// has to cover (unifiedGeometry), and whether to show at all (active).
Window {
    id: window

    // How far inside the place the glass is drawn (macOS 26 8 pt tile inset).
    readonly property int inset: Theme.space.s2

    flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
    color: "transparent"
    x: outline.unifiedGeometry.x
    y: outline.unifiedGeometry.y
    width: outline.unifiedGeometry.width
    height: outline.unifiedGeometry.height
    visible: outline.active

    // KWin's colors are the color scheme's: dark when its window color is.
    SystemPalette { id: system }
    Binding { target: Theme; property: "dark"; value: system.window.hslLightness < 0.5 }

    // Crystal-clear Liquid Glass law directly via ambrosia_glass.
    AmbrosiaKWin.BlurBehind {
        id: blur
        item: glass
        radius: glass.radius
        material: Theme.dark ? "clear_dark" : "clear"
        whole: true
    }

    Rectangle {
        id: glass
        x: outline.geometry.x - outline.unifiedGeometry.x + window.inset
        y: outline.geometry.y - outline.unifiedGeometry.y + window.inset
        width: Math.max(outline.geometry.width - 2 * window.inset, 0)
        height: Math.max(outline.geometry.height - 2 * window.inset, 0)
        radius: 16
        color: blur.whole
            ? "transparent"
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.24))
        border.width: 1.5
        border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.52) : Qt.rgba(1, 1, 1, 0.86)

        opacity: outline.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration === 0 ? 0 : Theme.fade.fast } }

        // Subtle inner vertical specular meniscus matching macOS 26 Liquid Glass.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1.5
            radius: Math.max(0, parent.radius - 1.5)
            color: "transparent"
            border.width: 1
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.08)
        }
    }
}
