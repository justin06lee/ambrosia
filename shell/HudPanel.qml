import QtQuick
import Ambrosia

// What the volume and brightness keys show, matched to live macOS 27.2.1:
// a 306x66 clear Liquid Glass capsule with a 22pt glyph and 16 segmented
// rounded ticks, or one line of text (the sound output that took over).
Item {
    id: panel

    property string glyph: "speaker"
    // 0 to 1.
    property real level: 0
    // Shown in place of the level when there is any.
    property string text: ""
    property bool dragging: false
    signal scrubbed(real level)
    signal iconClicked()

    readonly property int segments: 16
    readonly property int litSegments: Math.round(Math.max(0, Math.min(1, panel.level)) * segments)

    implicitWidth: Theme.size.hud.width
    implicitHeight: Theme.size.hud.height

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: height / 2
        tint: Theme.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(1, 1, 1, 0.28)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(1, 1, 1, 0.62)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.14)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    Icon {
        id: mark
        visible: panel.text === ""
        anchors { left: parent.left; leftMargin: 13; verticalCenter: parent.verticalCenter }
        name: panel.glyph === "speaker" ? "speakerHigh"
            : panel.glyph === "speakerOff" ? "speakerSlash"
            : panel.glyph
        size: 32
        weight: 2.15
        color: Theme.dark ? "#ffffff" : Theme.color.label.primary
        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            onClicked: panel.iconClicked()
        }
    }

    // 16 segmented pill ticks, as live macOS 26 draws them (4 pt tall, 2 pt gaps),
    // clickable and draggable directly on the HUD capsule.
    Item {
        id: ticksWrap
        visible: panel.text === ""
        anchors {
            left: parent.left; leftMargin: 62
            right: parent.right; rightMargin: 20
            verticalCenter: parent.verticalCenter
        }
        height: 28

        Row {
            id: ticks
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 2

            Repeater {
                model: panel.segments

                Rectangle {
                    required property int index
                    readonly property bool lit: index < panel.litSegments
                    width: (ticks.width - (panel.segments - 1) * ticks.spacing) / panel.segments
                    height: 4
                    radius: 2
                    color: lit
                        ? (Theme.dark ? "#ffffff" : Theme.color.label.primary)
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16))
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function emitAt(px) {
                panel.scrubbed(Math.max(0, Math.min(1, px / Math.max(1, width))));
            }
            onPressed: mouse => {
                panel.dragging = true;
                emitAt(mouse.x);
            }
            onPositionChanged: mouse => {
                if (pressed)
                    emitAt(mouse.x);
            }
            onReleased: panel.dragging = false
            onCanceled: panel.dragging = false
        }
    }

    Label {
        visible: panel.text !== ""
        anchors { fill: parent; leftMargin: Theme.size.hud.padding; rightMargin: Theme.size.hud.padding }
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: panel.text
        style: Theme.text.headline
    }
}
