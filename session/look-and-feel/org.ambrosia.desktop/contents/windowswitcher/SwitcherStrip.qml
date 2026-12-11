import QtQuick
import QtQuick.Shapes
import Ambrosia
import "icons.js" as Icons

// ⌘Tab's picture: the running apps as a row of large icons inside a full-height
// Liquid Glass capsule, the chosen one framed by a tight glass squircle halo
// with its own directional specular rim and crisp label below. Only the picture:
// WindowSwitcher.qml gives it KWin's list and keys, and a sheet draws it
// where KWin isn't (tools/qmlshot/sheets/switcher.qml).
Item {
    id: strip

    // Rows with at least a `caption`.
    property var model
    property int currentIndex: 0
    // The widest it may be; with more apps than fit, the icons shrink.
    property real maxWidth: 1200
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
    readonly property int endMargin: Math.round(margin + Math.min(22, iconSize * 0.2))
    readonly property int iconSize: Math.max(Theme.size.switcher.minimum,
        Math.min(Theme.size.switcher.icon, Math.floor((maxWidth - 2 * margin - 44) / Math.max(1, count)) - 2 * pad))
    readonly property int cell: iconSize + 2 * pad
    // Tight concentric squircle around the selected icon.
    readonly property real corner: iconSize * Theme.radius.iconCorner + pad
    // True full-height Liquid Glass capsule pill, as on macOS 26/27.
    readonly property real radius: implicitHeight / 2

    implicitWidth: Math.max(1, count) * cell + 2 * endMargin
    implicitHeight: cell + Theme.size.switcher.label + margin + Math.round(margin * 0.55)

    Glass {
        anchors.fill: parent
        material: "regular"
        radius: strip.radius
        shadow: Theme.color.shadow.panel
        ring: true
        compositorWhole: strip.compositorWhole
    }

    Row {
        x: strip.endMargin
        y: strip.margin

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

                width: strip.cell
                height: strip.cell + Theme.size.switcher.label
                // The chosen app's name may run wider than its icon.
                z: current ? 1 : 0

                // Selected app's nested Liquid Glass squircle halo with its
                // own subtle directional specular rim (top-left + bottom-right).
                Item {
                    id: halo
                    visible: app.current
                    width: strip.cell
                    height: strip.cell

                    readonly property real r: strip.corner
                    readonly property string ringSvg: width <= 2 || height <= 2 ? ""
                        : Icons.rect(0, 0, width, height, r) + Icons.rect(1, 1, width - 2, height - 2, Math.max(0, r - 1))

                    Rectangle {
                        anchors.fill: parent
                        radius: halo.r
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.09)
                    }

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: "transparent"
                            fillColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.28)
                            fillRule: ShapePath.OddEvenFill
                            PathSvg { path: halo.ringSvg }
                        }

                        ShapePath {
                            strokeColor: "transparent"
                            fillRule: ShapePath.OddEvenFill
                            fillGradient: LinearGradient {
                                x1: 0
                                y1: 0
                                x2: halo.width
                                y2: halo.height
                                GradientStop { position: 0.0; color: Theme.dark ? Qt.rgba(1, 1, 1, 0.44) : Qt.rgba(1, 1, 1, 0.80) }
                                GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0) }
                                GradientStop { position: 0.65; color: Qt.rgba(1, 1, 1, 0) }
                                GradientStop { position: 1.0; color: Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(1, 1, 1, 0.50) }
                            }
                            PathSvg { path: halo.ringSvg }
                        }
                    }
                }

                AppTile {
                    x: strip.pad
                    y: strip.pad
                    width: strip.iconSize
                    height: strip.iconSize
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

                // Soft shadow copy for legibility over colorful backgrounds through clear glass.
                Label {
                    visible: app.current && Theme.dark
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: strip.cell + 3
                    height: Theme.size.switcher.label
                    text: app.current ? strip.nameOf(app.model) : ""
                    style: Theme.text.callout
                    font.weight: Font.DemiBold
                    color: Qt.rgba(0, 0, 0, 0.55)
                }

                Label {
                    visible: app.current
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: strip.cell + 2
                    height: Theme.size.switcher.label
                    text: app.current ? strip.nameOf(app.model) : ""
                    style: Theme.text.callout
                    font.weight: Font.DemiBold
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
