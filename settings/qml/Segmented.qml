import QtQuick
import Ambrosia
import Settings

// A segmented control across its box, 24 tall with 6 corners (Sound's
// Output | Input): equal segments, the one chosen filled in the accent color.
Rectangle {
    id: control

    property var items: [] // [{text, value}]
    property var current
    property string accessibleLabel: ""
    signal chosen(var value)

    implicitWidth: Look.boxWidth - 2 * Look.boxPadding
    implicitHeight: Look.segmented
    radius: Look.segmentedRadius
    color: Look.face
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: (Theme.increaseContrast || Theme.showBorders)
        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.30))
        : "transparent"
    activeFocusOnTab: true
    Accessible.role: Accessible.PageTabList
    Accessible.name: accessibleLabel || (parent && parent.parent && parent.parent.label ? String(parent.parent.label) : (items && items.length > 0 ? items.map(it => it.text).join(" / ") : qsTr("Options")))

    function step(delta) {
        if (!items || items.length < 2) return;
        const idx = items.findIndex(it => it.value === current);
        const next = ((idx < 0 ? 0 : idx) + delta + items.length) % items.length;
        chosen(items[next].value);
    }
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)

    Rectangle {
        visible: control.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: control.radius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (Look.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }

    readonly property bool windowActive: {
        const w = control.Window.window;
        if (!w || (w.looksActive === undefined && !w.visible)) return true;
        return w.looksActive !== undefined ? Boolean(w.looksActive) : Boolean(w.active);
    }
    readonly property bool inactiveAccent: !windowActive || (!control.enabled && Boolean(control.Window.window?.underSheet))

    Row {
        anchors.fill: parent
        Repeater {
            model: control.items
            Item {
                id: segment
                required property var modelData
                readonly property bool chosen: control.current === modelData.value
                width: control.width / Math.max(1, control.items.length)
                height: control.height
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.text

                Rectangle {
                    anchors.fill: parent
                    radius: Look.segmentedRadius
                    visible: segment.chosen
                    color: control.inactiveAccent ? Look.selectionInactive : Look.accentBlue
                }
                Label {
                    anchors.centerIn: parent
                    text: segment.modelData.text
                    color: segment.chosen && !control.inactiveAccent ? Theme.accent.fg : Theme.color.label.primary
                }
                MouseArea { anchors.fill: parent; onClicked: control.chosen(segment.modelData.value) }
            }
        }
    }
}
