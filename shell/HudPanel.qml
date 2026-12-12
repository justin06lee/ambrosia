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

    readonly property int segments: 16
    readonly property int litSegments: Math.round(Math.max(0, Math.min(1, panel.level)) * segments)

    implicitWidth: Theme.size.hud.width
    implicitHeight: Theme.size.hud.height

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: height / 2
        shadow: null
        ring: true
    }

    Icon {
        id: mark
        visible: panel.text === ""
        anchors { left: parent.left; leftMargin: Theme.size.hud.padding; verticalCenter: parent.verticalCenter }
        name: panel.glyph
        size: Theme.size.hud.glyph
        weight: 1.85
        color: Theme.dark ? "#ffffff" : Theme.color.label.primary
    }

    // 16 segmented pill ticks, as live macOS 27.2.1 draws them.
    Row {
        id: ticks
        visible: panel.text === ""
        anchors {
            left: mark.right; leftMargin: Theme.size.hud.gap
            right: parent.right; rightMargin: 24
            verticalCenter: parent.verticalCenter
        }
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
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.16))
            }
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
