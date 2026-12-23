import QtQuick
import QtQuick.Shapes
import Ambrosia
import Files
import org.ambrosia.glass

// The flush Liquid Glass sidebar (macOS 27.2.1 Finder): a full-height
// translucent glass pane along the window's left edge, split from the folder
// by a crisp 1px vertical hairline divider.
Item {
    id: sidebar

    required property var finder

    readonly property bool glassy: pane.available
    readonly property bool clear: glassy && !Theme.reduceTransparency && sidebar.finder.looksActive
    property color fillTint: clear ? Finder.sidebarGlass : Finder.sidebar

    Behavior on fillTint {
        ColorAnimation { duration: Theme.reduceMotion ? 0 : 120 }
    }

    // Extend the GlassPane by windowRadius to the right under the opaque
    // content Backing so the visible glass has rounded left corners and a
    // razor-sharp vertical right edge along the divider.
    GlassPane {
        id: pane
        x: 0
        y: 0
        width: sidebar.width + Finder.windowRadius
        height: sidebar.height
        radius: Finder.windowRadius
        material: "regular"
        visible: !Theme.reduceTransparency && sidebar.fillTint.a < 1
    }

    // Rounded where the window is, square against the folder.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: sidebar.fillTint
            PathSvg {
                readonly property real r: sidebar.finder.full ? 0 : Finder.windowRadius
                readonly property real w: sidebar.width
                readonly property real h: sidebar.height
                path: w < 4 || h < 4 ? ""
                    : r <= 0 ? `M0 0H${w}V${h}H0Z`
                    : `M${r} 0H${w}V${h}H${r}A${r} ${r} 0 0 1 0 ${h - r}V${r}A${r} ${r} 0 0 1 ${r} 0Z`
            }
        }
    }
    Rectangle {
        anchors.right: parent.right
        width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        height: parent.height
        color: Finder.sidebarRim
    }

    TrafficLights {
        visible: !sidebar.finder.isPanel
        x: Finder.lightsX
        y: Finder.lightsY
        window: sidebar.finder.window
    }

    SidebarList {
        anchors.fill: parent
        anchors.topMargin: sidebar.finder.isPanel && sidebar.finder.panelKind === "open" ? 10 : Finder.sidebarInset + Finder.sidebarFirstRow
        anchors.rightMargin: 1
        leading: Finder.sidebarInset
        finder: sidebar.finder
    }
}
