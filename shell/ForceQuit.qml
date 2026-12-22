import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import org.kde.taskmanager as TaskManager
import Ambrosia

// Force Quit Applications, matched pixel-for-pixel to macOS 26 (⌥⌘Esc):
// 370x310 solid utility window (radius 16) with active red/green and
// disabled yellow traffic lights, bold title at x=84, dynamic instruction
// text, sharp 1pt bordered scroll list well (22pt full-bleed rows, 16x16
// icons), Command-Option-Escape hint, and full-capsule #246ef7 button.
Item {
    id: panel

    readonly property Region blurArea: Region { item: panel; radius: 16 }
    signal dragMoved(real dx, real dy)
    // The apps with a window, as { row, name, icon, appId }, read when this opens.
    property var running: []
    property int current: 0
    property string typed: ""
    onCurrentChanged: ensureVisible()
    Timer {
        id: clearTyped
        interval: 900
        onTriggered: panel.typed = ""
    }
    readonly property bool isFiles: {
        const app = running[current];
        if (!app) return false;
        return app.appId === "org.ambrosia.files" || app.name === "Files" || app.name === "Finder";
    }
    readonly property color ground: Theme.dark ? "#222121" : "#ffffff"
    readonly property color ink: Theme.dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color titleInk: Theme.dark ? "#a4a4a4" : "#646464"
    readonly property color wellBorder: Theme.dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color selFill: Theme.dark ? "#0059d1" : "#0064e1"

    function refresh(keepSelection) {
        const prevId = keepSelection && running[current] ? running[current].appId : "";
        const list = [];
        for (let row = 0; row < Apps.tasks.rowCount(); row++) {
            if (Apps.windowsOf(row).length === 0) continue;
            const index = Apps.tasks.makeModelIndex(row);
            const appId = Apps.get(index, TaskManager.AbstractTasksModel.AppId) || "";
            const name = Apps.get(index, TaskManager.AbstractTasksModel.AppName) || Apps.get(index, Qt.DisplayRole) || "";
            const entry = Apps.entryFor(appId, name);
            list.push({ row: row, appId: appId, name: entry?.name || name, icon: entry?.icon ?? "",
                        active: !!Apps.get(index, TaskManager.AbstractTasksModel.IsActive) });
        }
        // As a Mac's: by name, the file manager always last, the app in
        // front chosen.
        const files = (app) => app.appId === "org.ambrosia.files" || app.name === "Files" || app.name === "Finder";
        list.sort((a, b) => (files(a) - files(b)) || a.name.localeCompare(b.name, undefined, { sensitivity: "base" }));
        running = list;
        if (keepSelection && prevId !== "") {
            const idx = list.findIndex(app => app.appId === prevId);
            current = idx >= 0 ? idx : Math.max(0, Math.min(current, list.length - 1));
        } else {
            current = Math.max(0, list.findIndex(app => app.active));
        }
    }
    function move(step) {
        if (running.length > 0) current = Math.max(0, Math.min(running.length - 1, current + step));
    }
    function jump(index) {
        if (running.length > 0) current = Math.max(0, Math.min(running.length - 1, index));
    }
    function typeAhead(ch) {
        const c = String(ch ?? "").trim().toLowerCase();
        if (!c || running.length === 0) return;
        typed += c;
        clearTyped.restart();
        let idx = running.findIndex(app => app.name.toLowerCase().startsWith(typed));
        if (idx < 0 && typed.length > 1) {
            typed = c;
            idx = running.findIndex(app => app.name.toLowerCase().startsWith(typed));
        }
        if (idx >= 0) current = idx;
    }
    function ensureVisible() {
        if (current < 0 || list.height <= 0) return;
        const rowY = 2 + current * 22;
        const rowH = 22;
        if (rowY < list.contentY)
            list.contentY = rowY;
        else if (rowY + rowH > list.contentY + list.height)
            list.contentY = Math.max(0, rowY + rowH - list.height);
    }
    function accept() {
        const app = running[current];
        if (!app) return;
        if (isFiles) {
            Apps.forceQuit(app.row);
            Quickshell.execDetached(["ambrosia-files"]);
            Popups.forceQuitOpen = false;
            return;
        }
        Popups.confirm(Popups.forceQuitScreen ?? Popups.screen ?? Quickshell.screens[0], {
            title: `Do you want to force “${app.name}” to quit?`,
            text: "You will lose any unsaved changes.",
            accept: "Force Quit",
            action: () => Apps.forceQuit(app.row),
        });
    }

    onVisibleChanged: if (visible) refresh(false)

    Timer {
        interval: 1500
        repeat: true
        running: panel.visible
        onTriggered: panel.refresh(true)
    }

    width: 370
    height: 310

    // Soft macOS 26 floating utility window shadow.
    Rectangle {
        anchors.fill: parent
        radius: 16
        color: panel.ground
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowOpacity: Theme.dark ? 0.55 : 0.28
            shadowBlur: 1.0
            shadowVerticalOffset: 10
            blurMax: 48
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 16
        color: panel.ground
        clip: true

        MouseArea { anchors.fill: parent }

        // Title bar (32pt): red active, yellow disabled, green active, bold title at x=84.
        Item {
            id: titleBar
            width: parent.width
            height: 32

            MouseArea {
                anchors.fill: parent
                z: -1
                property real startX: 0
                property real startY: 0
                onPressed: (mouse) => { startX = mouse.x; startY = mouse.y; }
                onPositionChanged: (mouse) => {
                    if (pressed)
                        panel.dragMoved(mouse.x - startX, mouse.y - startY);
                }
            }

            // Red close orb (x=9, y=9, 14x14) — exact macOS 26 sRGB glass gradient.
            Rectangle {
                x: 9
                y: 9
                width: 14
                height: 14
                radius: 7
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.dark ? "#f8b8ae" : "#fbada7" }
                    GradientStop { position: 0.5; color: Theme.dark ? "#ee5a50" : "#e0554d" }
                    GradientStop { position: 1.0; color: Theme.dark ? "#f8c0b6" : "#f6b2b0" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.dark ? "#f8655a" : "#fe7066" }
                        GradientStop { position: 0.5; color: Theme.dark ? "#f55247" : "#fa7970" }
                        GradientStop { position: 1.0; color: Theme.dark ? "#ef675f" : "#f78f8a" }
                    }
                }
                MouseArea {
                    id: closeHit
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Popups.forceQuitOpen = false
                }
                Text {
                    visible: closeHit.containsMouse
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    color: "#4c0000"
                }
            }
            // Yellow minimize orb: disabled in macOS Force Quit Applications (x=32, y=9).
            Rectangle {
                x: 32
                y: 9
                width: 14
                height: 14
                radius: 7
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.dark ? "#b4b4b4" : "#eaeaee" }
                    GradientStop { position: 0.5; color: Theme.dark ? "#545353" : "#c8c8cc" }
                    GradientStop { position: 1.0; color: Theme.dark ? "#aeaeae" : "#e7e7eb" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.dark ? "#545353" : "#f4f4f8" }
                        GradientStop { position: 0.5; color: Theme.dark ? "#4b4b4b" : "#eff0f1" }
                        GradientStop { position: 1.0; color: Theme.dark ? "#484747" : "#f6f7f8" }
                    }
                }
            }
            // Green zoom orb (x=55, y=9, 14x14).
            Rectangle {
                x: 55
                y: 9
                width: 14
                height: 14
                radius: 7
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.dark ? "#aff58f" : "#5cc42d" }
                    GradientStop { position: 0.5; color: Theme.dark ? "#38c030" : "#2c7a26" }
                    GradientStop { position: 1.0; color: Theme.dark ? "#a5f58c" : "#8fcf76" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.dark ? "#42c510" : "#63cf30" }
                        GradientStop { position: 0.5; color: Theme.dark ? "#02bc00" : "#7dd459" }
                        GradientStop { position: 1.0; color: Theme.dark ? "#52c33c" : "#9fdf85" }
                    }
                }
            }

            Text {
                x: 84
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: "Force Quit Applications"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                font.letterSpacing: 0.09
                color: panel.titleInk
                renderType: Text.NativeRendering
            }
        }

        // Dynamic instruction copy matching macOS 26 verbatim.
        Text {
            x: 20
            y: 52.5
            width: parent.width - 40
            wrapMode: Text.Wrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            text: "If an app doesn’t respond for a while, select its name and click " + (panel.isFiles ? "Relaunch." : "Force Quit.")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: 0.12
            color: panel.ink
            renderType: Text.NativeRendering
        }

        // Sharp 1pt bordered scroll well (x=20, y=92, 330x158, radius 0).
        Rectangle {
            id: well
            x: 20
            y: 92
            width: 330
            height: 158
            radius: 0
            color: panel.ground
            border.width: 1
            border.color: panel.wellBorder

            Text {
                visible: panel.running.length === 0
                anchors.centerIn: parent
                text: "No apps are open"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: panel.titleInk
                renderType: Text.NativeRendering
            }

            Flickable {
                id: list
                anchors.fill: parent
                anchors.margins: 1
                contentHeight: rows.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: rows
                    width: list.width
                    topPadding: 2

                    Repeater {
                        model: panel.running
                        Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool chosen: index === panel.current
                            width: rows.width
                            height: 22
                            radius: 0
                            color: chosen ? panel.selFill : "transparent"

                            AppTile {
                                id: tile
                                x: 8
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                tiled: Theme.tileIcons.includes(row.modelData.icon)
                                iconStyle: Settings.iconStyle
                                accentColor: Theme.accent.bg
                                IconImage {
                                    anchors.fill: parent
                                    source: Quickshell.iconPath(Apps.iconName(row.modelData.icon), "application-x-executable")
                                }
                            }
                            Text {
                                anchors {
                                    left: tile.right
                                    leftMargin: 6
                                    right: parent.right
                                    rightMargin: 12
                                    verticalCenter: parent.verticalCenter
                                }
                                text: row.modelData.name
                                elide: Text.ElideRight
                                font.family: Theme.uiFont
                                font.pixelSize: 13
                                color: row.chosen ? "#ffffff" : panel.ink
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: panel.current = row.index
                                onDoubleClicked: panel.accept()
                            }
                        }
                    }
                }
            }
        }

        // Bottom-left shortcut hint.
        Text {
            x: 20
            y: 266.5
            lineHeightMode: Text.FixedHeight
            lineHeight: 13
            text: "You can open this window by pressing\nCommand-Option-Escape."
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.letterSpacing: -0.12
            color: panel.ink
            renderType: Text.NativeRendering
        }

        // Bottom-right full-capsule primary button (h=28, r=14, true sRGB #007aff).
        Rectangle {
            id: quit
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 266
            width: Math.max(84, quitLabel.implicitWidth + 20)
            height: 28
            radius: 14
            opacity: panel.running.length > 0 ? 1.0 : 0.45
            color: quitHit.pressed ? "#0062cc" : "#007aff"

            Text {
                id: quitLabel
                anchors.centerIn: parent
                text: panel.isFiles ? "Relaunch" : "Force Quit"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: "#ffffff"
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: quitHit
                anchors.fill: parent
                enabled: panel.running.length > 0
                onClicked: panel.accept()
            }
        }
    }
}
