import QtQuick
import QtQuick.Effects
import Ambrosia

// macOS 26 Dock Downloads Stack Fan view: up to 9 newest items arc gracefully
// upward from the Dock tile, each icon wearing a soft elevation shadow and a
// floating Liquid Glass filename pill beside it, topped by an "Open in Files"
// pill. Supports left-click open, right-click menu, and dragging files straight
// out into other windows.
Item {
    id: fan

    Accessible.role: Accessible.PopupMenu
    Accessible.name: Tr.fmt("%1 Stack", fan.folderName)

    // Rows of { name, path, url, icon, spare }.
    property var items: []
    property bool loading: false
    property string edge: "bottom"
    property string folderName: "Downloads"
    property int selectedIndex: -1
    signal hovered(int index)
    signal opened(int index, bool revealOnly)
    signal folderOpened
    signal itemMenuRequested(int index, real gx, real gy)

    readonly property int maxShown: 9
    readonly property int shownCount: Math.min(items.length, maxShown)
    readonly property int overflowCount: Math.max(0, items.length - shownCount)
    readonly property int iconSize: 52
    readonly property int stepY: 62
    readonly property int pillMaxW: 224
    readonly property int pillGap: 12
    readonly property int pad: 14
    readonly property int bottomPad: 18
    readonly property bool labelsRight: edge === "left"

    // Horizontal offset inside `fan` where the bottom-most icon's center sits,
    // so Overlay aligns the fan base dead-center over the Downloads Dock tile.
    readonly property real anchorX: labelsRight
        ? pad + iconSize / 2
        : width - pad - iconSize / 2

    readonly property int topActionHeight: 34
    implicitWidth: pad + pillMaxW + pillGap + iconSize + pad + 26
    implicitHeight: shownCount === 0
        ? 88
        : pad + topActionHeight + 10 + shownCount * stepY + bottomPad

    FontMetrics {
        id: pillMetrics
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.callout.size
        font.weight: Font.Medium
    }
    function elideMiddle(raw, maxW) {
        if (!raw || maxW <= 0) return "";
        if (pillMetrics.advanceWidth(raw) <= maxW) return raw;
        const ell = "…";
        const budget = maxW - pillMetrics.advanceWidth(ell);
        if (budget <= 0) return ell;
        const tailBudget = Math.max(budget * 0.42, Math.min(budget * 0.65, pillMetrics.advanceWidth(".jpeg") + 20));
        const headBudget = Math.max(8, budget - tailBudget);
        let tail = "";
        for (let i = raw.length - 1; i >= 0; i--) {
            const next = raw[i] + tail;
            if (pillMetrics.advanceWidth(next) > tailBudget) break;
            tail = next;
        }
        let head = "";
        const lim = raw.length - tail.length;
        for (let i = 0; i < lim; i++) {
            const next = head + raw[i];
            if (pillMetrics.advanceWidth(next) > headBudget) break;
            head = next;
        }
        return head.replace(/\s+$/, "") + ell + tail.replace(/^\s+/, "");
    }

    // Gentle fan-out progress when shown.
    property real progress: 0
    onVisibleChanged: {
        if (visible) {
            if (Settings.reduceMotion) {
                progress = 1;
            } else {
                progress = 0;
                openAnim.restart();
            }
        }
    }
    NumberAnimation {
        id: openAnim
        target: fan
        property: "progress"
        from: 0
        to: 1
        duration: 210
        easing.type: Easing.OutCubic
    }

    // Empty folder pill.
    Rectangle {
        visible: fan.shownCount === 0 && !fan.loading
        anchors.centerIn: parent
        width: emptyLabel.implicitWidth + 32
        height: 36
        radius: 18
        color: Theme.reduceTransparency
            ? (Theme.dark ? "#2c2b2a" : "#ececec")
            : (Theme.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.78) : Qt.rgba(0.98, 0.98, 0.99, 0.86))
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.12))
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.38)
            shadowBlur: 0.55
            shadowVerticalOffset: 4
        }
        Label {
            id: emptyLabel
            anchors.centerIn: parent
            text: Tr.fmt("No Items in %1", fan.folderName)
            style: Theme.text.callout
            font.weight: Font.Medium
            color: Theme.color.label.secondary
        }
    }

    // Top-of-arc "Open in Files" / "N more in Files ›" floating Liquid Glass pill.
    Item {
        id: moreItem
        visible: fan.shownCount > 0
        readonly property real arcCurve: Math.pow(fan.shownCount, 1.32) * 3.1
        readonly property real baseX: fan.labelsRight
            ? fan.anchorX + arcCurve
            : fan.anchorX - arcCurve
        readonly property real targetY: fan.height - fan.bottomPad - fan.shownCount * fan.stepY - fan.topActionHeight - 4
        x: Math.max(4, Math.min(fan.width - width - 4, baseX - width / 2))
        y: targetY + (1 - fan.progress) * 36
        opacity: fan.progress
        width: moreRow.implicitWidth + 24
        height: 28
        Accessible.role: Accessible.MenuItem
        Accessible.name: moreLabel.text

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: moreArea.containsMouse
                ? (Theme.reduceTransparency ? (Theme.dark ? "#3e3d3c" : "#ffffff") : (Theme.dark ? Qt.rgba(0.24, 0.24, 0.26, 0.78) : Qt.rgba(1, 1, 1, 0.84)))
                : (Theme.reduceTransparency ? (Theme.dark ? "#2c2b2a" : "#ececec") : (Theme.dark ? Qt.rgba(0.12, 0.12, 0.14, 0.64) : Qt.rgba(1, 1, 1, 0.70)))
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75
            border.color: (Theme.increaseContrast || Theme.showBorders)
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0.78))
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, Theme.dark ? 0.32 : 0.18)
                shadowBlur: 0.45
                shadowVerticalOffset: 3
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 13.5
                color: "transparent"
                border.width: 0.5
                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.08)
            }
        }
        Row {
            id: moreRow
            anchors.centerIn: parent
            spacing: 4
            Label {
                id: moreLabel
                anchors.verticalCenter: parent.verticalCenter
                text: fan.overflowCount > 0
                    ? `${fan.overflowCount} More in Files`
                    : "Open in Files"
                style: Theme.text.callout
                font.weight: Font.Medium
                color: Theme.color.label.primary
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "right"
                size: 12
                color: Theme.color.label.secondary
            }
        }
        MouseArea {
            id: moreArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: fan.folderOpened()
        }
    }

    // Fanned items: index 0 sits closest to the Dock tile, ascending up the curve.
    Repeater {
        model: fan.items.slice(0, fan.maxShown)

        delegate: Item {
            id: row
            required property int index
            required property var modelData

            readonly property bool hot: rowArea.containsMouse || pillArea.containsMouse || fan.selectedIndex === index
            readonly property real arcDx: Math.pow(index, 1.32) * 3.1
            readonly property real iconCx: fan.labelsRight
                ? fan.anchorX + arcDx
                : fan.anchorX - arcDx
            readonly property real iconCy: fan.height - fan.bottomPad - fan.iconSize / 2 - index * fan.stepY
            readonly property real targetY: iconCy - height / 2
            readonly property real restY: fan.height - fan.bottomPad - height / 2

            width: fan.width
            height: fan.iconSize + 8
            Accessible.role: Accessible.MenuItem
            Accessible.name: String(row.modelData.name ?? "")
            y: restY + (targetY - restY) * fan.progress
            opacity: Math.min(1, fan.progress * 1.4)
            z: hot ? 50 : (20 - index)

            // Drag carrier so items can be dragged straight out of the Fan into windows.
            Item {
                id: dragCarrier
                Drag.active: rowArea.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.MoveAction | Qt.CopyAction
                Drag.mimeData: ({ "text/uri-list": row.modelData.url || "" })
                Drag.hotSpot.x: fan.iconSize / 2
                Drag.hotSpot.y: fan.iconSize / 2
                Drag.onDragFinished: { x = 0; y = 0; }
            }

            // Icon / thumbnail with soft drop shadow & subtle fan-arc tilt.
            Item {
                id: iconBox
                x: row.iconCx - width / 2
                y: (row.height - height) / 2
                width: fan.iconSize
                height: fan.iconSize
                rotation: (fan.labelsRight ? 1 : -1) * row.index * 1.05 * fan.progress
                scale: (!Settings.reduceMotion && row.hot) ? 1.08 : 1.0
                Behavior on scale { NumberAnimation { duration: Settings.reduceMotion ? 0 : 120; easing.type: Easing.OutCubic } }

                Image {
                    id: art
                    anchors.fill: parent
                    source: row.modelData.icon
                    sourceSize: Qt.size(2 * width, 2 * height)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    onStatusChanged: if (status === Image.Error && row.modelData.spare) source = row.modelData.spare
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Qt.rgba(0, 0, 0, 0.46)
                        shadowBlur: 0.55
                        shadowVerticalOffset: 4
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    drag.target: (pressedButtons & Qt.LeftButton) ? dragCarrier : null
                    onEntered: fan.hovered(row.index)
                    onPressed: mouse => {
                        if (mouse.button === Qt.LeftButton)
                            iconBox.grabToImage(res => dragCarrier.Drag.imageSource = res.url);
                    }
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            const pt = iconBox.mapToItem(null, mouse.x, mouse.y);
                            fan.itemMenuRequested(row.index, pt.x, pt.y - Settings.menuBarHeight);
                            return;
                        }
                        fan.opened(row.index, !!(mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)));
                    }
                }
            }

            // Floating macOS 26 Liquid Glass filename pill beside the icon.
            Rectangle {
                id: pill
                readonly property string labelText: fan.elideMiddle(row.modelData.name, fan.pillMaxW - 24)
                width: Math.min(fan.pillMaxW, nameLabel.implicitWidth + 24)
                height: 26
                radius: 13
                x: fan.labelsRight
                    ? iconBox.x + iconBox.width + fan.pillGap
                    : Math.max(4, iconBox.x - fan.pillGap - width)
                anchors.verticalCenter: iconBox.verticalCenter
                color: row.hot
                    ? Theme.accent.bg
                    : (Theme.reduceTransparency
                        ? (Theme.dark ? "#2c2b2a" : "#ececec")
                        : (Theme.dark ? Qt.rgba(0.12, 0.12, 0.14, 0.64) : Qt.rgba(1, 1, 1, 0.70)))
                border.width: row.hot
                    ? ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                    : ((Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75)
                border.color: row.hot
                    ? Theme.accent.fg
                    : ((Theme.increaseContrast || Theme.showBorders)
                        ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0.78)))
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, Theme.dark ? 0.30 : 0.18)
                    shadowBlur: 0.42
                    shadowVerticalOffset: 3
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.5
                    radius: 12.5
                    color: "transparent"
                    border.width: 0.5
                    border.color: row.hot
                        ? Qt.rgba(1, 1, 1, 0.28)
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.08))
                }

                Label {
                    id: nameLabel
                    anchors.centerIn: parent
                    text: pill.labelText
                    style: Theme.text.callout
                    font.weight: Font.Medium
                    color: row.hot ? Theme.accent.fg : Theme.color.label.primary
                }

                MouseArea {
                    id: pillArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onEntered: fan.hovered(row.index)
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            const pt = pill.mapToItem(null, mouse.x, mouse.y);
                            fan.itemMenuRequested(row.index, pt.x, pt.y - Settings.menuBarHeight);
                            return;
                        }
                        fan.opened(row.index, !!(mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)));
                    }
                }
            }
        }
    }
}
