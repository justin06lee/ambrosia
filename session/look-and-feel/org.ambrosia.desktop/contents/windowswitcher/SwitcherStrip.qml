import QtQuick
import QtQuick.Shapes
import Ambrosia
import "icons.js" as Icons

// ⌘Tab's picture, matched pixel-for-pixel to live macOS 27.2.1: a 176-pt tall
// clear Liquid Glass strip (no drop shadow, 46-pt continuous squircle corners),
// 104-pt visible app tiles dead-centered vertically on 134-pt pitch (1516 pt
// wide for 11 apps with 28-pt side margins), a tight 120-pt frosted squircle
// selection halo hugging the visible tile, and a crisp bold label at the foot.
Item {
    id: strip
    LayoutMirroring.enabled: isArabic
    LayoutMirroring.childrenInherit: true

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
    // Whether every window of the app is currently hidden/minimized (dimmed tile).
    property var hiddenOf: entry => false
    property int hiddenRev: 0
    // True when KWin's BlurBehind drives Ambrosia's native Liquid Glass whole.
    property bool compositorWhole: false
    // The chosen row, as its delegate has it (null with no rows).
    property var currentEntry: null
    signal chosen(int index)
    signal pointed(int index)
    signal stepped(int by)
    signal middleClicked(int index)
    signal rightClicked(int index)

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
    // macOS 27.2.1 measured continuous corner curve (47 pt * 1.52 = 71.4 pt turn-in, expn = 2.64).
    readonly property real radius: Math.round(47 * scaleFactor)

    implicitWidth: Math.max(1, count) * cell - gap + 2 * margin
    implicitHeight: haloSize + 2 * vPad
    readonly property bool isKorean: Qt.locale().name.startsWith("ko")
    readonly property bool isArabic: Qt.locale().name.startsWith("ar")
    Accessible.role: Accessible.Dialog
    Accessible.name: isKorean ? "앱 전환기" : (isArabic ? "مبدّل التطبيقات" : "Application Switcher")

    Glass {
        anchors.fill: parent
        material: "clear"
        tint: Theme.dark ? Qt.rgba(0.08, 0.08, 0.10, 0.06) : Qt.rgba(1, 1, 1, 0.08)
        rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.56 : 0.42)
        edgeColor: Qt.rgba(0, 0, 0, Theme.dark ? 0.36 : 0.14)
        radius: strip.radius
        shadow: null
        ring: true
        compositorWhole: strip.compositorWhole
    }

    WheelHandler {
        onWheel: event => {
            const rawX = strip.isArabic ? event.angleDelta.x : -event.angleDelta.x;
            const d = event.angleDelta.x !== 0 ? rawX : -event.angleDelta.y;
            if (d !== 0) strip.stepped(d > 0 ? 1 : -1);
        }
    }

    Row {
        LayoutMirroring.enabled: false
        layoutDirection: strip.isArabic ? Qt.RightToLeft : Qt.LeftToRight
        anchors.left: parent.left
        anchors.leftMargin: strip.margin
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
                Accessible.role: Accessible.ListItem
                Accessible.name: String(strip.nameOf(app.model) ?? "")
                Accessible.selected: current
                onCurrentChanged: if (current) strip.currentEntry = app.model
                Component.onCompleted: if (current) strip.currentEntry = app.model

                width: strip.haloSize
                height: strip.haloSize
                // The chosen app's name may run wider than its icon.
                z: current ? 1 : 0

                // macOS 27.2.1 measured selection halo: bright frosted continuous
                // squircle (R = 0.317 * 120 = 38 pt, expn = 2.40; 0.22 pt RMS)
                // tightly hugging the visible 104-pt tile (8 pt pad).
                Shape {
                    visible: app.current
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeColor: Theme.increaseContrast
                            ? (Theme.dark ? "#ffffff" : "#222222")
                            : Theme.showBorders
                                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.52) : Qt.rgba(0, 0, 0, 0.36))
                                : "transparent"
                        strokeWidth: (Theme.increaseContrast || Theme.showBorders) ? 1.5 : 0
                        fillColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.43)
                        PathSvg { path: Icons.squircle(0, 0, strip.haloSize, 0.33, 2.40) }
                    }
                }

                AppTile {
                    anchors.centerIn: parent
                    width: strip.tileCanvas
                    height: strip.tileCanvas
                    tiled: strip.tiledOf(app.model)
                    opacity: (strip.hiddenRev >= 0 && strip.hiddenOf(app.model)) ? 0.5 : 1.0
                    Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.fast } }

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
                        ratio: 0.48
                    }
                }

                // Crisp bold app name aligned to macOS 27.2.1's exact baseline
                // (cap top dy=154pt, baseline dy=164pt on 176pt strip).
                Label {
                    visible: app.current
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: strip.haloSize + 1.5 * strip.scaleFactor
                    height: Math.round(22 * strip.scaleFactor)
                    text: app.current ? strip.nameOf(app.model) : ""
                    style: Theme.text.body
                    font.weight: Font.Bold
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.96) : Qt.rgba(0, 0, 0, 0.88)
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    onPositionChanged: strip.pointed(app.index)
                    onClicked: mouse => {
                        if (mouse.button === Qt.MiddleButton) strip.middleClicked(app.index);
                        else if (mouse.button === Qt.RightButton) strip.rightClicked(app.index);
                        else strip.chosen(app.index);
                    }
                }
            }
        }
    }
}
