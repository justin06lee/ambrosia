import QtQuick
import Ambrosia

// ⌘Tab's picture, matched pixel-for-pixel to live macOS 27.2.1: a 176-pt tall
// clear Liquid Glass strip (no drop shadow, 46-pt continuous squircle corners),
// 104-pt visible app tiles dead-centered vertically on 134-pt pitch (1516 pt
// wide for 11 apps with 28-pt side margins), a tight 120-pt frosted squircle
// selection halo hugging the visible tile, and a crisp bold label at the foot.
Item {
    id: strip

    // Rows with at least a `caption`.
    property var model
    property int currentIndex: 0
    // The widest it may be; with more apps than fit, the icons shrink.
    property real maxWidth: 1560
    // Draws one app's icon, filling its parent, whose `entry` is the row.
    property Component icon
    // What to call a row's app.
    property var nameOf: entry => entry.caption
    // Whether a row's icon is drawn on a tile of its own (ours are); one
    // that isn't is set on a plain tile.
    property var tiledOf: entry => true
    // What a row's app says of itself: its count (0: none) and how far
    // along something is (0 to 1; under 0: nothing), as the Dock shows them.
    property var badgeOf: entry => 0
    property var progressOf: entry => -1
    // True when KWin's BlurBehind drives Ambrosia's native Liquid Glass whole.
    property bool compositorWhole: false
    // The chosen row, as its delegate has it (null with no rows).
    property var currentEntry: null
    signal chosen(int index)
    signal pointed(int index)

    readonly property int count: apps.count
    readonly property int pad: Theme.size.switcher.pad
    readonly property int margin: Theme.size.switcher.margin
    readonly property int gap: 14
    readonly property int iconSize: Math.max(Theme.size.switcher.minimum,
        Math.min(Theme.size.switcher.icon, Math.floor((maxWidth - 2 * margin) / Math.max(1, count)) - 2 * pad - gap))
    // AppTile draws the visible squircle at 208/256 of its canvas; scale up so
    // the visible tile fills the full measured 104-pt macOS icon size (as Dock does).
    readonly property int tileCanvas: Math.round(iconSize * 256 / 208)
    readonly property int haloSize: iconSize + 2 * pad
    readonly property int cell: haloSize + gap
    readonly property real scaleFactor: iconSize / Theme.size.switcher.icon
    // macOS 27.2.1: 176 pt tall for 104-pt icons, icons vertically centered
    // with 36 pt above & below (28 pt above & below the 120-pt halo).
    readonly property int vPad: Math.max(20, Math.round(28 * scaleFactor))
    // Concentric squircle tightly hugging the 104-pt visible tile (8 pt pad).
    readonly property real corner: iconSize * Theme.radius.iconCorner + pad
    // macOS 27.2.1 measured continuous corner curve (46 pt * 1.28 = 59 pt turn-in).
    readonly property real radius: Math.round(46 * scaleFactor)

    implicitWidth: Math.max(1, count) * cell - gap + 2 * margin
    implicitHeight: haloSize + 2 * vPad

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: strip.radius
        shadow: null
        ring: true
        compositorWhole: strip.compositorWhole
    }

    Row {
        x: strip.margin
        y: strip.vPad
        spacing: strip.gap

        Repeater {
            id: apps
            model: strip.model

            delegate: Item {
                id: app

                required property int index
                required property var model
                readonly property bool current: index === strip.currentIndex
                onCurrentChanged: if (current) strip.currentEntry = app.model
                Component.onCompleted: if (current) strip.currentEntry = app.model

                width: strip.haloSize
                height: strip.haloSize
                // The chosen app's name may run wider than its icon.
                z: current ? 1 : 0

                // macOS 27.2.1 measured selection halo: bright frosted squircle
                // tightly hugging the visible 104-pt tile (8 pt pad).
                Rectangle {
                    visible: app.current
                    anchors.fill: parent
                    radius: strip.corner
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.26) : Qt.rgba(0, 0, 0, 0.12)
                }

                AppTile {
                    anchors.centerIn: parent
                    width: strip.tileCanvas
                    height: strip.tileCanvas
                    tiled: strip.tiledOf(app.model)

                    Loader {
                        readonly property var entry: app.model
                        anchors.fill: parent
                        sourceComponent: strip.icon
                    }
                }

                Item {
                    x: strip.pad
                    y: strip.pad

                    IconProgress {
                        progress: strip.progressOf(app.model)
                        icon: strip.iconSize
                    }
                    Badge {
                        count: strip.badgeOf(app.model)
                        icon: strip.iconSize
                    }
                }

                // Crisp bold app name tucked cleanly inside the bottom margin (y = 158pt).
                Label {
                    visible: app.current
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: strip.haloSize + Math.max(4, Math.round(6 * strip.scaleFactor))
                    height: Theme.size.switcher.label
                    text: app.current ? strip.nameOf(app.model) : ""
                    style: Theme.text.body
                    font.weight: Font.Bold
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: strip.pointed(app.index)
                    onClicked: strip.chosen(app.index)
                }
            }
        }
    }
}
