import QtQuick
import QtQuick.Effects
import Ambrosia

// Mission Control's strip of the desktops, under the menu bar: their names
// in a row, and once the pointer has been on it, a small picture of each
// with its name under it. A click goes to one; the pointer on a picture
// shows a button that removes it; the + at the right end adds one. Only the
// picture: MissionScreen.qml gives it KWin's desktops and what to draw in
// each, and a sheet draws it where KWin isn't
// (tools/qmlshot/sheets/mission-control.qml).
Item {
    id: bar
    LayoutMirroring.enabled: isArabic
    LayoutMirroring.childrenInherit: true

    // Rows of { name, current }, in order.
    property var spaces: []
    // Pictures rather than names alone.
    property bool open: false
    // A screen's width over its height: the shape of a picture.
    property real aspect: 16 / 9
    // Draws what is behind the bar (the wallpaper, blurred), filling it.
    property Component backdrop
    // Draws one desktop, filling its parent, whose `entry` is the row.
    property Component shot
    signal picked(int index)
    signal removed(int index)
    signal added()
    signal reordered(int fromIndex, int toIndex)

    property int dragFrom: -1
    property int dragTarget: -1

    property bool reduceMotion: false

    // 0 names only, 1 pictures: everything between follows it.
    property real reveal: open ? 1 : 0
    Behavior on reveal {
        enabled: !bar.reduceMotion
        NumberAnimation { duration: Theme.spring.snappy.duration; easing.type: Easing.OutCubic }
    }

    readonly property int pad: 27
    readonly property int nameRow: 24
    readonly property int closedHeight: Theme.size.mission.bar
    readonly property int openHeight: 146
    readonly property int shotHeight: 92
    readonly property int shotWidth: Math.max(40, Math.round(91.125 * (Number.isFinite(aspect) && aspect > 0 ? aspect : 16 / 9)))

    readonly property color ringAccent: Theme.accentName === "blue" ? "#3b99fc" : Theme.accent.bg
    // Highlighted while a window is dragged over the + button to make a new Space.
    property bool plusDropHighlight: false

    readonly property bool isKorean: Qt.locale().name.startsWith("ko")
    readonly property bool isArabic: Qt.locale().name.startsWith("ar")
    function trText(s) {
        if (isKorean) {
            if (s === "Desktop") return "데스크탑";
            if (s === "Add Desktop") return "데스크탑 추가";
        } else if (isArabic) {
            if (s === "Desktop") return "سطح المكتب";
            if (s === "Add Desktop") return "إضافة سطح مكتب";
        }
        return s;
    }
    function localizeSpaceName(raw) {
        const s = String(raw ?? "");
        if (s === "Desktop") return trText("Desktop");
        const m = /^Desktop\s+(\d+)$/.exec(s);
        if (m) return trText("Desktop") + " " + m[1];
        return s;
    }
    function closeSpaceName(label) {
        const d = localizeSpaceName(label) || trText("Desktop");
        if (isKorean) return d + " 닫기";
        if (isArabic) return "إغلاق " + d;
        return "Close " + d;
    }

    // The row a point of the bar is on, or -1: where a dragged window lands.
    function indexAt(x, y) {
        if (y < 0 || y > height) return -1;
        for (let i = 0; i < items.count; i++) {
            const item = items.itemAt(i);
            if (!item) continue;
            const left = row.x + item.x;
            if (x >= left && x <= left + item.width) return i;
        }
        return -1;
    }

    // Whether a dragged window is over the trailing + button (right in LTR, left in RTL).
    function isOverPlus(x, y) {
        if (y < 0 || y > height) return false;
        return isArabic
            ? (x >= 0 && x <= plus.x + plus.width + 16)
            : (x >= plus.x - 16 && x <= width);
    }

    implicitHeight: closedHeight + (openHeight - closedHeight) * reveal
    clip: true

    // A click on the bar itself is nobody's: it doesn't leave Mission Control.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    Loader {
        anchors.fill: parent
        visible: !Theme.reduceTransparency
        sourceComponent: bar.backdrop
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.reduceTransparency
            ? (Theme.dark ? "#1e1e1e" : "#dcdcdc")
            : (Theme.dark ? Qt.rgba(0.16, 0.18, 0.22, 0.32) : Qt.rgba(0.96, 0.97, 0.99, 0.44))
    }

    // Subtle hairline the bar ends on.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        color: Theme.increaseContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10))
    }

    Row {
        id: row

        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height
        spacing: Theme.space.s8 + (Theme.space.s5 - Theme.space.s8) * bar.reveal

        Repeater {
            id: items
            model: bar.spaces

            delegate: Item {
                id: space

                required property int index
                required property var modelData
                readonly property bool current: Boolean(modelData && modelData.current === true)

                width: name.implicitWidth + (bar.shotWidth - name.implicitWidth) * bar.reveal
                height: bar.height
                opacity: bar.dragFrom === space.index ? 0.55 : 1.0
                Accessible.role: Accessible.PageTab
                Accessible.name: bar.localizeSpaceName((space.modelData && space.modelData.name) ?? "")
                Accessible.selected: space.current

                // Drop-target indicator when dragging another Space onto this slot.
                Rectangle {
                    visible: bar.dragFrom >= 0 && bar.dragTarget === space.index && bar.dragFrom !== space.index
                    x: bar.isArabic
                        ? (bar.dragFrom < space.index ? -9 : parent.width + 6)
                        : (bar.dragFrom < space.index ? parent.width + 6 : -9)
                    y: bar.pad
                    width: 3
                    height: bar.shotHeight
                    radius: 1.5
                    color: bar.ringAccent
                    z: 20
                }

                // The desktop's picture, with rounded corners.
                Item {
                    id: picture

                    y: bar.pad
                    width: bar.shotWidth
                    height: bar.shotHeight
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: bar.reveal > 0
                    opacity: bar.reveal
                    scale: 0.6 + 0.4 * bar.reveal
                    transformOrigin: Item.Top

                    Item {
                        anchors.fill: parent
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: corners
                        }

                        Loader {
                            readonly property var entry: space.modelData
                            anchors.fill: parent
                            sourceComponent: bar.shot
                        }
                    }

                    Rectangle {
                        id: corners
                        anchors.fill: parent
                        radius: 2
                        visible: false
                        layer.enabled: true
                    }

                    // The active desktop: crisp 3pt Apple blue ring (#3b99fc) measured in true sRGB on macOS 26.
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 4
                        color: "transparent"
                        border.width: 3
                        border.color: space.current ? bar.ringAccent : Qt.rgba(1, 1, 1, over.hovered ? 0.55 : 0)
                    }

                    // Removes the desktop; its windows go to the one beside it.
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: -width / 3
                        y: -height / 3
                        width: Theme.space.s5
                        height: width
                        radius: width / 2
                        visible: over.hovered && bar.spaces.length > 1 && bar.reveal === 1
                        color: Theme.color.material.thick.tint
                        border.width: 1
                        border.color: Theme.color.glass.edge
                        Accessible.role: Accessible.Button
                        Accessible.name: bar.closeSpaceName(String((space.modelData && space.modelData.name) ?? ""))

                        Repeater {
                            model: [45, -45]
                            Rectangle {
                                required property int modelData
                                anchors.centerIn: parent
                                width: Theme.space.s2 + 2
                                height: 1.5
                                radius: 1
                                rotation: modelData
                                color: Theme.color.label.primary
                                antialiasing: true
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: bar.removed(space.index)
                        }
                    }
                }

                Label {
                    id: name
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: (bar.closedHeight - height) / 2 * (1 - bar.reveal)
                        + (bar.pad + bar.shotHeight) * bar.reveal
                    height: bar.nameRow
                    text: bar.localizeSpaceName((space.modelData && space.modelData.name) ?? "")
                    style: Theme.text.callout
                    font.weight: Font.Normal
                    color: Theme.dark
                        ? (space.current || over.hovered ? Qt.rgba(1, 1, 1, 0.94) : Qt.rgba(1, 1, 1, 0.65))
                        : (space.current || over.hovered ? Qt.rgba(0, 0, 0, 0.88) : Qt.rgba(0, 0, 0, 0.58))
                    textFormat: Text.PlainText
                }

                HoverHandler { id: over }
                MouseArea {
                    id: spaceDrag
                    anchors.fill: parent
                    z: -1
                    property real pressX: 0
                    property bool dragging: false
                    onPressed: (mouse) => {
                        pressX = mouse.x;
                        dragging = false;
                    }
                    onPositionChanged: (mouse) => {
                        if (!pressed || bar.reveal < 0.9 || bar.spaces.length < 2)
                            return;
                        if (!dragging && Math.abs(mouse.x - pressX) > 10) {
                            dragging = true;
                            bar.dragFrom = space.index;
                        }
                        if (dragging) {
                            const pt = mapToItem(bar, mouse.x, mouse.y);
                            const hit = bar.indexAt(pt.x, pt.y);
                            bar.dragTarget = hit >= 0 ? hit : bar.dragTarget;
                        }
                    }
                    onReleased: (mouse) => {
                        if (dragging) {
                            const from = bar.dragFrom;
                            const to = bar.dragTarget;
                            bar.dragFrom = -1;
                            bar.dragTarget = -1;
                            dragging = false;
                            if (from >= 0 && to >= 0 && from !== to)
                                bar.reordered(from, to);
                        } else if (mouse.x >= 0 && mouse.x <= width && mouse.y >= 0 && mouse.y <= height) {
                            bar.picked(space.index);
                        }
                    }
                    onCanceled: {
                        bar.dragFrom = -1;
                        bar.dragTarget = -1;
                        dragging = false;
                    }
                }
            }
        }
    }

    // Another desktop (+ button at far right, 20x20pt glyph, 16pt from right edge).
    Item {
        id: plus

        anchors.right: parent.right
        anchors.rightMargin: 8
        width: 36
        height: bar.height
        Accessible.role: Accessible.Button
        Accessible.name: bar.trText("Add Desktop")

        Rectangle {
            anchors.centerIn: parent
            width: 28
            height: 28
            radius: 14
            color: bar.plusDropHighlight ? Qt.rgba(bar.ringAccent.r, bar.ringAccent.g, bar.ringAccent.b, 0.28)
                : adding.pressed ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14))
                : overPlus.hovered ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.62))
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.36))
            border.width: bar.plusDropHighlight ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
            border.color: bar.plusDropHighlight
                ? bar.ringAccent
                : Theme.increaseContrast
                    ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.10))

            Repeater {
                model: [0, 90]
                Rectangle {
                    required property int modelData
                    anchors.centerIn: parent
                    width: 14
                    height: 1.75
                    radius: 0.9
                    rotation: modelData
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.88) : Qt.rgba(0, 0, 0, 0.68)
                }
            }
        }

        HoverHandler { id: overPlus }
        TapHandler { id: adding; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: bar.added() }
    }
}
