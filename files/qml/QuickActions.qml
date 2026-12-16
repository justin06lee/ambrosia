import QtQuick
import Ambrosia

// Finder's quick actions under a preview, in its last 70 points: Rotate
// Left, Markup and More… for a picture, Markup and More… for a PDF, More…
// for anything else. Rotate Left turns a picture Files can write back, and
// More… then offers what the shortcut menu's Quick Actions does; Markup,
// and More… for anything else, have nothing behind them and show disabled.
Item {
    id: actions

    property string name // the item's, for its kind
    property bool picture
    // The item and its window, for the actions that do something.
    property url item
    property var finder: null
    readonly property bool acts: finder !== null && picture && item.toString() !== "" && FileOps.pictures([item])

    readonly property var buttons: {
        const pdf = name.toLowerCase().endsWith(".pdf");
        return (picture && !pdf ? [["rotateLeft", "Rotate Left"], ["markup", "Markup"]] : pdf ? [["markup", "Markup"]] : [])
            .concat([["moreCircle", "More…"]]);
    }

    // Read once here: the buttons' bindings outlive the Finder singleton as
    // the window closes.
    readonly property real pitch: Finder.quickActionPitch
    readonly property real glyphMiddle: Finder.quickActionGlyph
    readonly property real labelBase: Finder.quickActionBase

    implicitHeight: Finder.previewPaneFoot

    Repeater {
        model: actions.buttons
        Item {
            id: button
            required property int index
            required property var modelData
            readonly property real middle: actions.width / 2 + (index - (actions.buttons.length - 1) / 2) * actions.pitch
            readonly property bool works: actions.acts
            readonly property color ink: !works ? Theme.color.label.tertiary : press.pressed ? Theme.color.label.primary : Theme.color.label.secondary
            enabled: works

            Glyph {
                x: button.middle - width / 2
                y: actions.glyphMiddle - height / 2
                size: 20
                name: button.modelData[0]
                color: button.ink
            }
            Label {
                id: caption
                x: button.middle - width / 2
                y: actions.labelBase - baselineOffset
                style: Theme.text.caption
                text: button.modelData[1]
                color: button.ink
            }
            MouseArea {
                id: press
                x: button.middle - actions.pitch / 2
                y: actions.glyphMiddle - 16
                width: actions.pitch
                height: actions.labelBase + 8 - y
                Accessible.role: Accessible.Button
                Accessible.name: button.modelData[1]
                onClicked: {
                    if (button.modelData[0] === "rotateLeft") {
                        actions.finder.rotateLeft([actions.item]);
                    } else if (button.modelData[0] === "markup") {
                        App.markup(actions.item);
                    } else {
                        const at = press.mapToItem(null, width / 2, 0);
                        actions.finder.quickActionsMenu(actions.item, at.x, at.y);
                    }
                }
            }
        }
    }
}
