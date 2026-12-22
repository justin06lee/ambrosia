import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import "icons.js" as Icons

// An app's icon in its place. One of ours is drawn on its tile already; any
// other (Firefox's fox, Breeze's own) is set on a plain tile of the same
// shape, as macOS 27 does with an icon that wasn't drawn for it, so a row of
// apps is a row of tiles. Supports macOS 27.3 Golden Gate Icon & widget styles:
// "default" (full color), "dark" (obsidian), "clear" (monochrome glass), "tinted" (accent glass).
//
// Only QtQuick + QtQuick.Effects/Shapes, so KWin's switcher can use it too.
Item {
    id: tile

    // Whether the icon has a tile of its own.
    property bool tiled: true
    // macOS 27.3 Appearance -> Icon & widget style: "default" | "dark" | "clear" | "tinted"
    property string iconStyle: "default"
    property color accentColor: Theme.accent.bg
    // Non-squircle Dock items (Downloads folder, Trash basket) skip the squircle glass rim.
    property bool squircleRim: true
    default property alias icon: holder.data

    // A tile's side on its canvas, and a plain icon's on the tile.
    readonly property real side: width * 208 / 256
    readonly property real inset: 0.74
    readonly property bool styled: iconStyle === "dark" || iconStyle === "clear" || iconStyle === "tinted"

    Shape {
        visible: !tile.tiled
        x: (tile.width - tile.side) / 2
        y: (tile.height - tile.side) / 2
        width: tile.side
        height: tile.side
        preferredRendererType: Shape.CurveRenderer

        // The tile, adapting its backdrop to macOS 27.3 Icon & widget style.
        ShapePath {
            strokeColor: tile.iconStyle === "clear" || tile.iconStyle === "tinted"
                ? Qt.rgba(1, 1, 1, 0.36)
                : tile.iconStyle === "dark"
                ? Qt.rgba(1, 1, 1, 0.14)
                : Qt.rgba(0, 0, 0, 0.12)
            strokeWidth: Math.max(1, tile.side / 208)
            fillGradient: LinearGradient {
                y2: tile.side
                GradientStop {
                    position: 0
                    color: tile.iconStyle === "dark" ? "#2e2e30"
                        : tile.iconStyle === "clear" ? Qt.rgba(1, 1, 1, 0.28)
                        : tile.iconStyle === "tinted" ? Qt.rgba(tile.accentColor.r, tile.accentColor.g, tile.accentColor.b, 0.30)
                        : "#ffffff"
                }
                GradientStop {
                    position: 1
                    color: tile.iconStyle === "dark" ? "#1b1b1d"
                        : tile.iconStyle === "clear" ? Qt.rgba(1, 1, 1, 0.14)
                        : tile.iconStyle === "tinted" ? Qt.rgba(tile.accentColor.r, tile.accentColor.g, tile.accentColor.b, 0.18)
                        : "#e4e4e9"
                }
            }
            PathSvg { path: Icons.squircle(0, 0, tile.side) }
        }
    }

    Item {
        id: holder
        anchors.centerIn: parent
        width: tile.tiled ? tile.width : Math.round(tile.side * tile.inset)
        height: tile.tiled ? tile.height : width
        opacity: tile.iconStyle === "clear" ? 0.86 : 1.0
        layer.enabled: tile.styled
        layer.effect: MultiEffect {
            // Note: in Qt6 MultiEffect, saturation runs AFTER colorization, so tinted
            // keeps saturation 0.0 and lets colorization replace the hue with accentColor.
            saturation: tile.iconStyle === "clear" ? -1.0 : 0.0
            brightness: tile.iconStyle === "dark" ? -0.22
                : tile.iconStyle === "clear" ? 0.10
                : tile.iconStyle === "tinted" ? -0.06 : 0.0
            contrast: tile.iconStyle === "dark" ? 0.20
                : tile.iconStyle === "clear" ? 0.10
                : tile.iconStyle === "tinted" ? 0.22 : 0.0
            colorization: tile.iconStyle === "tinted" ? 0.82 : 0.0
            colorizationColor: tile.accentColor
        }
    }

    // Subtle Liquid Glass top/bottom specular meniscus rim on styled icons (macOS 27.3).
    Shape {
        visible: tile.styled && tile.squircleRim
        x: (tile.width - tile.side) / 2
        y: (tile.height - tile.side) / 2
        width: tile.side
        height: tile.side
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeWidth: Math.max(1, tile.side / 104)
            strokeColor: tile.iconStyle === "dark" ? Qt.rgba(1, 1, 1, 0.18)
                : tile.iconStyle === "tinted" ? Qt.rgba(1, 1, 1, 0.34)
                : Qt.rgba(1, 1, 1, 0.42)
            PathSvg { path: Icons.squircle(0.5, 0.5, tile.side - 1) }
        }
    }
}
