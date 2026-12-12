import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import Settings
import org.ambrosia.glass

// The flush Liquid Glass sidebar (macOS 27.2.1 System Settings): full-height
// translucent glass pane along the window's left edge with a crisp 1px hairline
// divider, holding the traffic lights, the search pill and the pane groups.
Item {
    id: sidebar

    required property var settings
    readonly property alias search: search
    // Positions inside the panel, from the window's.
    readonly property int inset: Look.sidebarInset
    readonly property bool flush: inset === 0

    // Glass where the compositor has our effect (org.ambrosia.glass), and
    // see-through only in the window in front, as a Mac's sidebar is: the
    // window leaves a hole under it then (Backing.qml). Solid otherwise.
    readonly property bool glassy: pane.available
    readonly property bool clear: glassy && sidebar.settings.looksActive
    readonly property int room: 24
    property color fillTint: clear ? Look.sidebarGlass : Look.sidebar

    Behavior on fillTint {
        ColorAnimation { duration: 120 }
    }

    // Floating-mode shadow (unused when flush).
    Item {
        id: cast
        visible: !sidebar.flush
        anchors.fill: parent
        anchors.margins: -sidebar.room
        layer.enabled: !sidebar.flush
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: outline
        }

        Rectangle {
            x: sidebar.room
            y: sidebar.room
            width: sidebar.width
            height: sidebar.height
            radius: Look.sidebarRadius
            color: Look.sidebar
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: Theme.dark ? 0.4 : 0.09
                shadowBlur: 0.5
                shadowVerticalOffset: 1
                blurMax: 24
            }
        }
    }

    Item {
        id: outline
        anchors.fill: cast
        visible: false
        layer.enabled: !sidebar.flush

        Rectangle {
            x: sidebar.room
            y: sidebar.room
            width: sidebar.width
            height: sidebar.height
            radius: Look.sidebarRadius
        }
    }

    // When flush, extend the GlassPane by windowRadius to the right under the
    // opaque content Backing so the visible glass has rounded left corners and
    // a razor-sharp vertical right edge along the hairline divider.
    GlassPane {
        id: pane
        x: 0
        y: 0
        width: sidebar.flush ? sidebar.width + Look.windowRadius : sidebar.width
        height: sidebar.height
        radius: sidebar.flush ? Look.windowRadius : Look.sidebarRadius
        material: "regular"
        visible: sidebar.fillTint.a < 1
    }

    // Flush sidebar fill: rounded on the left corners, square on the right.
    Shape {
        visible: sidebar.flush
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: sidebar.fillTint
            PathSvg {
                readonly property real r: Look.windowRadius
                readonly property real w: sidebar.width
                readonly property real h: sidebar.height
                path: w < 4 || h < 4 ? ""
                    : `M${r} 0H${w}V${h}H${r}A${r} ${r} 0 0 1 0 ${h - r}V${r}A${r} ${r} 0 0 1 ${r} 0Z`
            }
        }
    }
    Rectangle {
        visible: sidebar.flush
        anchors.right: parent.right
        width: 1
        height: parent.height
        color: Look.sidebarRim
    }

    // Floating sidebar fill (unused when flush).
    Rectangle {
        id: panel
        visible: !sidebar.flush
        anchors.fill: parent
        radius: Look.sidebarRadius
        color: sidebar.fillTint
        border.width: 0.5
        border.color: Look.sidebarRim
    }

    TrafficLights {
        x: Look.lightsX - sidebar.inset
        y: Look.lightsY - sidebar.inset
        window: sidebar.settings
        closable: !sidebar.settings.underSheet
    }

    SearchField {
        id: search
        x: Look.searchX - sidebar.inset
        y: Look.searchY - sidebar.inset
        enabled: !sidebar.settings.underSheet
        opacity: enabled ? 1 : Look.sheetFadeIcon
        onAccepted: {
            const first = Panes.listed(text)[0]?.[0];
            if (first)
                sidebar.settings.choose(first.id);
        }
    }

    Flickable {
        id: list
        y: Look.listTop - sidebar.inset
        width: parent.width
        height: parent.height - y
        contentHeight: groups.implicitHeight + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: groups
            width: parent.width
            spacing: Look.groupGap

            Repeater {
                model: Panes.listed(search.text)
                Column {
                    id: group
                    required property var modelData
                    width: groups.width

                    Repeater {
                        model: group.modelData
                        Item {
                            id: row
                            required property var modelData
                            readonly property bool current: sidebar.settings.sidebarPane === modelData.id
                            readonly property bool lit: current && sidebar.settings.looksActive && !sidebar.settings.underSheet
                            width: group.width
                            height: Look.row

                            Rectangle {
                                x: Look.rowX - sidebar.inset
                                width: Look.rowWidth
                                height: parent.height
                                radius: Look.rowRadius
                                visible: row.current
                                color: row.lit ? Theme.accent.bg : sidebar.settings.underSheet ? Look.selectionUnderSheet : Look.selectionInactive
                            }
                            PaneIcon {
                                x: Look.rowIconX - sidebar.inset
                                opacity: sidebar.settings.underSheet ? Look.sheetFadeIcon : 1
                                anchors.verticalCenter: parent.verticalCenter
                                glyph: row.modelData.glyph
                                tint: row.modelData.tint
                            }
                            Label {
                                x: Look.rowLabelX - sidebar.inset
                                width: Look.rowX - sidebar.inset + Look.rowWidth - x - 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.name
                                elide: Text.ElideRight
                                opacity: sidebar.settings.underSheet ? Look.sheetFade : 1
                                color: row.lit ? Theme.accent.fg : Theme.color.label.primary
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: !sidebar.settings.underSheet
                                onClicked: sidebar.settings.choose(row.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}
