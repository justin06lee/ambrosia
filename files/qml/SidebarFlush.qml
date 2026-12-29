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
    property bool settled: false
    Component.onCompleted: Qt.callLater(() => sidebar.settled = true)
    property color fillTint: clear ? Finder.sidebarGlass : Finder.sidebar

    Behavior on fillTint {
        enabled: sidebar.settled && !Theme.reduceMotion
        ColorAnimation { duration: 120 }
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

    readonly property bool isSavePanel: sidebar.finder.isPanel && sidebar.finder.panelKind === "save"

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

    // Expanded Save panel top 32pt titlebar strip over the sidebar (close/min disabled, zoom green active)
    Item {
        visible: sidebar.isSavePanel
        width: parent.width
        height: 32.5
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"
                fillColor: Theme.dark ? "#252221" : "#ffffff"
                PathSvg {
                    readonly property real r: sidebar.finder.full ? 0 : Finder.windowRadius
                    readonly property real w: sidebar.width
                    path: w < 4 ? "" : (r <= 0 ? `M0 0H${w}V32H0Z` : `M${r} 0H${w}V32H0V${r}A${r} ${r} 0 0 1 ${r} 0Z`)
                }
            }
        }
        Rectangle {
            y: 32
            width: parent.width
            height: 0.5
            color: Theme.dark ? "#383634" : "#e8e8e8"
        }
        Row {
            x: 11
            y: 9
            spacing: 8
            Repeater {
                model: 3
                Rectangle {
                    required property int index
                    readonly property bool isZoom: index === 2 && sidebar.finder.looksActive
                    width: 14
                    height: 14
                    radius: 7
                    color: "transparent"
                    Rectangle {
                        visible: isZoom && Theme.dark
                        anchors.fill: parent
                        radius: 7
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#b0f690" }
                            GradientStop { position: 0.26; color: "#209400" }
                            GradientStop { position: 0.74; color: "#209400" }
                            GradientStop { position: 1.0; color: "#b0f690" }
                        }
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 1; radius: 6
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#44c316" }
                                GradientStop { position: 0.45; color: "#02bc00" }
                                GradientStop { position: 1.0; color: "#4fc33a" }
                            }
                        }
                    }
                    Rectangle {
                        visible: isZoom && !Theme.dark
                        anchors.fill: parent
                        radius: 7
                        border.width: 0.75
                        border.color: "#44ac20"
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#59c923" }
                            GradientStop { position: 0.48; color: "#6bd241" }
                            GradientStop { position: 1.0; color: "#9ee082" }
                        }
                    }
                    Rectangle {
                        visible: !isZoom && Theme.dark
                        anchors.fill: parent
                        radius: 7
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#b2b2b1" }
                            GradientStop { position: 0.28; color: "#555451" }
                            GradientStop { position: 0.72; color: "#52514e" }
                            GradientStop { position: 1.0; color: "#aeaead" }
                        }
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 1; radius: 6
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#5b5a58" }
                                GradientStop { position: 1.0; color: "#504f4c" }
                            }
                        }
                    }
                    Rectangle {
                        visible: !isZoom && !Theme.dark
                        anchors.fill: parent
                        radius: 7
                        border.width: 0.75
                        border.color: "#d2d1d5"
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#efeff0" }
                            GradientStop { position: 0.55; color: "#ebebee" }
                            GradientStop { position: 1.0; color: "#ececf1" }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.right: parent.right
        y: sidebar.isSavePanel ? 32 : 0
        width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        height: parent.height - y
        color: Finder.sidebarRim
    }

    TrafficLights {
        visible: !sidebar.finder.isPanel
        x: Finder.lightsX
        y: Finder.lightsY
        window: sidebar.finder.window
    }

    SidebarList {
        id: sbList
        anchors.fill: parent
        anchors.topMargin: sidebar.finder.isPanel ? (sidebar.isSavePanel ? 42 : 10) : Finder.sidebarInset + Finder.sidebarFirstRow
        anchors.rightMargin: 1
        leading: 0
        showScrollbar: false
        finder: sidebar.finder
    }

    ScrollTrack {
        parent: sidebar
        flickable: sbList
        surface: "sidebar"
        topPad: sidebar.isSavePanel ? 35 : (sidebar.finder.isPanel ? 3 : Finder.sidebarInset + Finder.sidebarFirstRow + 3)
        bottomPad: 3
        rightPad: 3
    }
}
