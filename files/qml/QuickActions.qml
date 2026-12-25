import QtQuick
import Ambrosia

// Finder's quick actions under a preview, in its last 70 points: Rotate
// Left, Markup and More… for a picture; Markup and More… for a PDF; More…
// for any other local item. Rotate Left turns a picture Files can write back,
// Markup opens Preview in Markup mode for both pictures and PDFs, and More…
// opens the kind-aware Quick Actions menu.
Item {
    id: actions

    property string name // the item's, for its kind
    property bool picture
    // The item and its window, for the actions that do something.
    property url item
    property var finder: null

    readonly property bool isPdf: name.toLowerCase().endsWith(".pdf")
    readonly property bool hasLocalItem: finder !== null && item.toString().startsWith("file:")
    readonly property bool canPictureAct: hasLocalItem && picture && !isPdf && FileOps.pictures([item])
    readonly property bool canMarkup: hasLocalItem && (canPictureAct || isPdf)

    readonly property var buttons: {
        // Trigger reactive re-eval when Prefs.quickActionsDisabled changes.
        const disabled = Prefs.quickActionsDisabled;
        const list = [];
        if (picture && !isPdf) {
            if (!disabled.includes("rotateLeft"))
                list.push(["rotateLeft", "Rotate Left"]);
            if (!disabled.includes("markup"))
                list.push(["markup", "Markup"]);
        } else if (isPdf) {
            if (!disabled.includes("markup"))
                list.push(["markup", "Markup"]);
        }
        list.push(["moreCircle", "More…"]);
        return list;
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
            readonly property string kind: modelData[0]
            readonly property real middle: actions.width / 2 + (index - (actions.buttons.length - 1) / 2) * actions.pitch
            readonly property bool works: kind === "rotateLeft" ? actions.canPictureAct
                                        : kind === "markup"     ? actions.canMarkup
                                        : actions.hasLocalItem
            readonly property color ink: !works ? Theme.color.label.tertiary : press.pressed ? Theme.color.label.primary : Finder.listSecondaryInk
            enabled: works
            activeFocusOnTab: works
            Accessible.role: Accessible.Button
            Accessible.name: modelData[1]
            function trigger() {
                if (!works)
                    return;
                if (button.kind === "rotateLeft") {
                    actions.finder.rotateLeft([actions.item]);
                } else if (button.kind === "markup") {
                    App.markup(actions.item);
                } else {
                    const at = press.mapToItem(null, press.width / 2, 0);
                    actions.finder.quickActionsMenu(actions.item, at.x, at.y);
                }
            }
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    button.trigger();
                    event.accepted = true;
                }
            }

            Rectangle {
                visible: button.activeFocus && button.focusReason === Qt.TabFocusReason
                x: button.middle - actions.pitch / 2 + 2
                y: actions.glyphMiddle - 16
                width: actions.pitch - 4
                height: actions.labelBase + 8 - y
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
            }

            Glyph {
                x: button.middle - width / 2
                y: actions.glyphMiddle - height / 2
                size: 18
                name: button.kind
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
                cursorShape: button.works ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: button.trigger()
            }
        }
    }
}
