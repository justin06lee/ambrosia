import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import Ambrosia

// macOS Stage Manager left-edge (or right-edge when Dock is on the left)
// recent app strip. Shows up to 5 inactive open apps as floating Liquid Glass
// cards; clicking switches stage (hiding others), Shift-clicking adds the app
// to the current stage, and right-clicking offers quick stage actions.
PanelWindow {
    id: strip

    readonly property bool onRight: Settings.dockPosition === "left"
    readonly property bool shown: Settings.stageManager && Apps.stageApps.length > 0 && !Apps.activeFullScreen
    readonly property bool tucked: Apps.activeMaximized && !stripHover.hovered && Popups.kind === ""
    readonly property int cardWidth: 118
    readonly property int cardHeight: 78
    readonly property int cardGap: 12

    visible: shown
    anchors {
        left: !onRight
        right: onRight
        top: true
        bottom: true
    }
    margins {
        top: Settings.menuBarHeight + 18
        bottom: Settings.dockAutohide ? 24 : (Settings.dockSize + 36)
        left: onRight ? 0 : 12
        right: onRight ? 12 : 0
    }
    implicitWidth: cardWidth + 16
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "ambrosia-stage-strip"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region { item: strip.tucked ? edgeSensor : stripCol }
    BackgroundEffect.blurRegion: Region { item: strip.tucked ? null : stripCol; radius: 14 }

    HoverHandler { id: stripHover }

    // Thin edge hotzone that summons Stage Manager when a maximized window covers the edge.
    Item {
        id: edgeSensor
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: strip.onRight ? undefined : parent.left
            right: strip.onRight ? parent.right : undefined
        }
        width: 4
    }

    Column {
        id: stripCol
        anchors.verticalCenter: parent.verticalCenter
        x: (strip.tucked && !Settings.reduceMotion) ? (strip.onRight ? strip.width + 20 : -(strip.width + 20)) : Math.round((strip.width - width) / 2)
        opacity: strip.tucked ? 0 : 1
        Behavior on x { NumberAnimation { duration: Settings.reduceMotion ? 0 : 200; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : 160 } }
        spacing: strip.cardGap

        Repeater {
            model: Apps.stageApps

            Item {
                id: card
                required property var modelData
                required property int index
                readonly property bool hovered: cardMa.containsMouse
                readonly property string iconName: Apps.iconName(modelData.icon || modelData.appId || "")
                readonly property int badgeCount: Badges.count(modelData.appId)

                width: strip.cardWidth
                height: strip.cardHeight
                Accessible.role: Accessible.Button
                Accessible.name: card.modelData.windowCount > 1 ? Tr.fmt("%1, %2 windows", card.modelData.appName, card.modelData.windowCount) : card.modelData.appName
                scale: Settings.reduceMotion ? 1.0 : (cardMa.pressed ? 0.96 : (hovered ? 1.05 : 1.0))
                Behavior on scale { NumberAnimation { duration: Settings.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic } }

                // Stacked second-window card peek behind multi-window apps.
                Rectangle {
                    visible: card.modelData.windowCount > 1
                    anchors.fill: parent
                    anchors.leftMargin: 5
                    anchors.rightMargin: -5
                    anchors.topMargin: -4
                    anchors.bottomMargin: 4
                    radius: 13
                    color: Theme.dark ? Qt.rgba(0.18, 0.18, 0.20, 0.65) : Qt.rgba(0.92, 0.92, 0.94, 0.70)
                    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75
                    border.color: (Theme.increaseContrast || Theme.showBorders)
                        ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.60))
                }

                // Liquid Glass stage card surface (regular frost prevents stacked back-card bleed-through).
                Glass {
                    anchors.fill: parent
                    material: "regular"
                    tint: Theme.dark ? Qt.rgba(0.16, 0.16, 0.18, 0.86) : Qt.rgba(0.97, 0.97, 0.98, 0.88)
                    radius: 14
                    ring: true
                }

                // Subtle hover selection rim.
                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: "transparent"
                    border.width: card.hovered ? 1.5 : ((Theme.increaseContrast || Theme.showBorders) ? 1.25 : 0.75)
                    border.color: card.hovered
                        ? Theme.accent.bg
                        : ((Theme.increaseContrast || Theme.showBorders)
                            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.55)))
                }

                // Mini window titlebar chrome at top of card.
                Row {
                    anchors { top: parent.top; left: parent.left; topMargin: 7; leftMargin: 9 }
                    spacing: 3.5
                    opacity: 0.72
                    Rectangle { width: 5; height: 5; radius: 2.5; color: "#ff5f57" }
                    Rectangle { width: 5; height: 5; radius: 2.5; color: "#febc2e" }
                    Rectangle { width: 5; height: 5; radius: 2.5; color: "#28c840" }
                }

                // Window count badge (when > 1 window).
                Rectangle {
                    visible: card.modelData.windowCount > 1
                    anchors { top: parent.top; right: parent.right; topMargin: 5; rightMargin: 7 }
                    width: Math.max(16, countLbl.implicitWidth + 8)
                    height: 15
                    radius: 7.5
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.14)
                    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                    border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.34)
                    Label {
                        id: countLbl
                        anchors.centerIn: parent
                        text: String(card.modelData.windowCount)
                        font.pixelSize: 10
                        font.weight: 600
                        color: Theme.color.label.primary
                    }
                }

                // Centered AppTile icon + badge.
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 16
                    width: 38
                    height: 38

                    AppTile {
                        anchors.fill: parent
                        tiled: Theme.tileIcons.includes(card.iconName)
                        iconStyle: Settings.iconStyle
                        accentColor: Theme.accent.bg
                        IconImage {
                            anchors.fill: parent
                            source: Quickshell.iconPath(card.iconName, "application-x-executable")
                        }
                    }

                    Badge {
                        count: card.badgeCount
                        icon: 38
                    }
                }

                // App name label at card foot.
                Label {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        leftMargin: 8
                        rightMargin: 8
                        bottomMargin: 6
                    }
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    text: card.modelData.appName
                    textFormat: Text.PlainText
                    font.pixelSize: 11
                    font.weight: 600
                    color: Theme.color.label.primary
                }

                MouseArea {
                    id: cardMa
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            const pt = card.mapToItem(null, mouse.x, mouse.y);
                            const row = card.modelData.row;
                            const name = card.modelData.appName;
                            const items = [
                                { text: Tr.fmt("Switch to %1", name), action: () => Apps.switchStage(row, false) },
                                { text: Tr.t("Add to Current Stage"), action: () => Apps.switchStage(row, true) },
                                { text: Tr.t("Show All Windows"), action: () => Apps.showWindows(row) },
                            ];
                            const wins = Apps.windowsOf(row);
                            if (wins.length > 1) {
                                items.push({ separator: true });
                                for (let wi = 0; wi < Math.min(wins.length, 6); wi++) {
                                    const w = wins[wi];
                                    const title = Apps.windowTitle(w, name);
                                    items.push({ text: title, action: () => Apps.activateWindow(w) });
                                }
                            }
                            items.push(
                                { separator: true },
                                { text: Tr.fmt("Hide %1", name), action: () => Apps.hideRow(row) },
                                { text: Tr.fmt("Quit %1", name), action: () => Apps.quit(row) },
                                { separator: true },
                                { text: Tr.t("Turn Off Stage Manager"), action: () => Settings.stageManager = false }
                            );
                            if (!strip.screen) return;
                            const sx = strip.onRight
                                ? (strip.screen.width - strip.implicitWidth - 12 + pt.x)
                                : (12 + pt.x);
                            const sy = Settings.menuBarHeight + 18 + pt.y;
                            Popups.openMenu(strip.screen, "stage-" + card.modelData.appId, items,
                                Math.max(8, Math.min(sx, strip.screen.width - 210)),
                                Math.max(8, Math.min(sy, Math.max(8, strip.screen.height - 260))));
                            return;
                        }
                        const add = (mouse.modifiers & Qt.ShiftModifier) !== 0;
                        Apps.switchStage(card.modelData.row, add);
                    }
                }
            }
        }
    }
}
