import QtQuick
import Ambrosia

// What the volume and brightness keys show, matched to live macOS 27.2.1:
// a 306x66 clear Liquid Glass capsule with a 22pt glyph and 16 segmented
// rounded ticks, or one line of text (the sound output that took over).
Item {
    id: panel
    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true

    property string glyph: "speaker"
    // 0 to 1.
    property real level: 0
    // Shown in place of the level when there is any.
    property string text: ""
    property bool dragging: false
    signal scrubbed(real level, bool silent)
    signal iconClicked(bool altHeld)
    signal settingsRequested()

    readonly property int segments: 16
    readonly property int litSegments: Math.round(Math.max(0, Math.min(1, panel.level)) * segments)

    implicitWidth: Theme.size.hud.width
    implicitHeight: Theme.size.hud.height
    Accessible.role: Accessible.ProgressBar
    Accessible.name: panel.text !== "" ? panel.text : (panel.glyph + " " + Math.round(panel.level * 100) + "%")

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
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) panel.settingsRequested();
                else panel.iconClicked((mouse.modifiers & Qt.AltModifier) !== 0);
            }
        }
    }

    // 16 segmented pill ticks, as live macOS 26 draws them (4 pt tall, 2 pt gaps),
    // clickable and draggable directly on the HUD capsule. Keep horizontal bar LTR.
    Item {
        id: ticksWrap
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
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
                        : (Theme.increaseContrast
                            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.44) : Qt.rgba(0, 0, 0, 0.34))
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16)))
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            function emitAt(px, silent) {
                panel.scrubbed(Math.max(0, Math.min(1, px / Math.max(1, width))), silent);
            }
            onPressed: mouse => {
                if (mouse.button === Qt.RightButton) {
                    panel.settingsRequested();
                    return;
                }
                panel.dragging = true;
                emitAt(mouse.x, (mouse.modifiers & Qt.ShiftModifier) !== 0);
            }
            onPositionChanged: mouse => {
                if (pressed && (mouse.buttons & Qt.LeftButton))
                    emitAt(mouse.x, (mouse.modifiers & Qt.ShiftModifier) !== 0);
            }
            onReleased: panel.dragging = false
            onCanceled: panel.dragging = false
            onWheel: wheel => {
                const d = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
                if (d === 0) return;
                const fine = (wheel.modifiers & Qt.ShiftModifier) && (wheel.modifiers & Qt.AltModifier);
                const step = fine ? (1 / (panel.segments * 4)) : (1 / panel.segments);
                panel.scrubbed(Math.max(0, Math.min(1, panel.level + (d > 0 ? step : -step))), (wheel.modifiers & Qt.ShiftModifier) !== 0 && !fine);
                wheel.accepted = true;
            }
        }
    }

    Row {
        visible: panel.text !== ""
        anchors.centerIn: parent
        spacing: 10
        Icon {
            visible: panel.glyph !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: panel.glyph
            size: 22
            weight: 1.9
            color: Theme.dark ? "#ffffff" : Theme.color.label.primary
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, panel.width - 2 * Theme.size.hud.padding - (panel.glyph !== "" ? 32 : 0))
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: panel.text
            style: Theme.text.headline
        }
    }
}
