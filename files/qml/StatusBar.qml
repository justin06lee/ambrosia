import QtQuick
import QtQuick.Effects
import Ambrosia
import Files

// The status bar along the window's bottom (View ▸ Show Status Bar, ⌘/):
// item count / selection and free disk space centered, plus Finder's 80 pt
// icon-size slider on the right edge in Icon View (measured from macOS 26).
Rectangle {
    id: bar

    required property var finder

    height: Finder.statusBar
    color: Finder.statusBarFill

    // Read again when the folder or what is in it changes.
    readonly property string room: {
        finder.model.count;
        return App.roomOn(finder.url);
    }
    readonly property string words: {
        const count = finder.model.count;
        const items = count === 1 ? "1 item" : count.toLocaleString(Qt.locale(), "f", 0) + " items";
        const chosen = finder.selectedCount;
        const what = chosen > 0 ? chosen.toLocaleString(Qt.locale(), "f", 0) + " of " + count.toLocaleString(Qt.locale(), "f", 0) + " selected" : items;
        return room !== "" && !finder.searching ? what + ", " + room + " available" : what;
    }

    // Subtle macOS 26 top edge bevel + 0.5 pt divider rule at y = 0.
    Rectangle {
        width: parent.width
        height: 0.5
        y: -0.5
        color: Finder.statusBarBevel
    }
    Rectangle {
        width: parent.width
        height: 0.5
        y: 0.5
        color: Finder.statusBarRule
    }

    Label {
        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width - (slider.visible ? 220 : 26))
        elide: Text.ElideMiddle
        text: bar.words
        style: Theme.text.callout
        color: Theme.color.label.secondary
    }

    // macOS 26 Icon View size slider: 80 pt track, 16 pt right inset, 4 pt track height,
    // 17×14 pt pure-white rounded pill knob; 24..204 pt range puts default 64 pt at x + 14 pt.
    Item {
        id: slider
        visible: bar.finder.view === "icon"
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        width: 80
        height: 24

        readonly property int minSize: 20
        readonly property int maxSize: 212
        readonly property real knobW: 17.5
        readonly property real knobH: 14.5
        readonly property real travel: width - knobW
        readonly property real frac: Math.max(0, Math.min(1, ((bar.finder.iconSize ?? 64) - minSize) / (maxSize - minSize)))
        readonly property real knobX: Math.round(frac * travel * 2) / 2

        function setFromX(px) {
            const f = Math.max(0, Math.min(1, (px - knobW / 2) / travel));
            const raw = minSize + f * (maxSize - minSize);
            bar.finder.iconSize = Math.round(raw / 4) * 4;
        }

        // Unfilled track
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 4
            radius: 2
            color: Finder.statusSliderTrack
        }

        // Active accent fill left of knob
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: 0
            width: Math.max(4, slider.knobX + slider.knobW / 2)
            height: 4
            radius: 2
            color: Finder.statusSliderFill
        }

        // Pure-white 17×14 pt pill knob
        Rectangle {
            id: knob
            x: slider.knobX
            anchors.verticalCenter: parent.verticalCenter
            width: slider.knobW
            height: slider.knobH
            radius: height / 2
            color: "#ffffff"
            border.width: Finder.dark ? 0 : 0.5
            border.color: Qt.rgba(0, 0, 0, 0.08)

            layer.enabled: !Finder.dark
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.10)
                shadowBlur: 0.20
                shadowVerticalOffset: 1
                shadowHorizontalOffset: 0
            }
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            onPressed: (mouse) => slider.setFromX(mouse.x)
            onPositionChanged: (mouse) => { if (pressed) slider.setFromX(mouse.x); }
        }
    }
}
