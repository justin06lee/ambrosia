import Quickshell
import Quickshell.Widgets
import QtQuick
import org.kde.taskmanager as TaskManager
import Ambrosia

// Force Quit Applications, as ⌥⌘Esc shows on a Mac: the apps with a window
// open, one chosen, and a button that ends it without asking it anything
// (after we ask once). The arrows move, Return is the button, Escape closes.
Item {
    id: panel

    readonly property Region blurArea: Region { item: panel; radius: 26 }
    // The apps with a window, as { row, name, icon, appId }, read when this opens.
    property var running: []
    property int current: 0
    readonly property bool isFiles: {
        const app = running[current];
        if (!app) return false;
        return app.appId === "org.ambrosia.files" || app.name === "Files" || app.name === "Finder";
    }

    function refresh() {
        const list = [];
        for (let row = 0; row < Apps.tasks.rowCount(); row++) {
            if (Apps.windowsOf(row).length === 0) continue;
            const index = Apps.tasks.makeModelIndex(row);
            const appId = Apps.get(index, TaskManager.AbstractTasksModel.AppId) || "";
            const name = Apps.get(index, TaskManager.AbstractTasksModel.AppName) || Apps.get(index, Qt.DisplayRole) || "";
            const entry = Apps.entryFor(appId, name);
            list.push({ row: row, appId: appId, name: entry?.name || name, icon: entry?.icon ?? "" });
        }
        running = list;
        current = 0;
    }
    function move(step) {
        if (running.length > 0) current = Math.max(0, Math.min(running.length - 1, current + step));
    }
    function accept() {
        const app = running[current];
        if (!app) return;
        if (isFiles) {
            Apps.forceQuit(app.row);
            Quickshell.execDetached(["ambrosia-files"]);
            Popups.close();
            return;
        }
        Popups.confirm(Popups.screen, {
            title: `Do you want to force “${app.name}” to quit?`,
            text: "You will lose any unsaved changes.",
            accept: "Force Quit",
            action: () => Apps.forceQuit(app.row),
        });
    }

    onVisibleChanged: if (visible) refresh()

    width: 340
    height: content.implicitHeight + 2 * Theme.space.s5

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: 26
        tint: Theme.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.66) : Qt.rgba(1, 1, 1, 0.72)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.48) : Qt.rgba(1, 1, 1, 0.88)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.14)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: content
        x: Theme.space.s5
        y: Theme.space.s5
        width: parent.width - 2 * Theme.space.s5
        spacing: Theme.space.s3

        Label {
            width: parent.width
            text: "Force Quit Applications"
            style: Theme.text.headline
        }
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            text: "If an app doesn't respond for a while, select its name and click Force Quit."
            style: Theme.text.callout
            color: Theme.color.label.secondary
        }

        // The list, in a well as a Mac's is.
        Rectangle {
            width: parent.width
            height: Math.max(rows.implicitHeight, 3 * 28) + 2 * Theme.space.s1
            radius: 12
            color: Theme.dark ? "#38000000" : "#0b000000"
            border.width: 0.5
            border.color: Theme.dark ? "#24ffffff" : "#16000000"

            Label {
                visible: panel.running.length === 0
                anchors.centerIn: parent
                text: "No apps are open"
                color: Theme.color.label.secondary
            }

            Column {
                id: rows
                x: Theme.space.s1
                y: Theme.space.s1
                width: parent.width - 2 * Theme.space.s1

                Repeater {
                    model: panel.running
                    Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool chosen: index === panel.current
                        width: rows.width
                        height: 28
                        radius: 8
                        color: chosen ? Theme.accent.bg : "transparent"

                        AppTile {
                            id: tile
                            x: Theme.space.s1
                            anchors.verticalCenter: parent.verticalCenter
                            width: 22
                            height: 22
                            tiled: Theme.tileIcons.includes(row.modelData.icon)
                            IconImage {
                                anchors.fill: parent
                                source: Quickshell.iconPath(Apps.iconName(row.modelData.icon), "application-x-executable")
                            }
                        }
                        Label {
                            anchors { left: tile.right; leftMargin: Theme.space.s2; right: parent.right; rightMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
                            text: row.modelData.name
                            elide: Text.ElideRight
                            color: row.chosen ? Theme.accent.fg : Theme.color.label.primary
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

        Item {
            width: parent.width
            height: quit.height

            PushButton {
                id: quit
                anchors.right: parent.right
                width: 112
                text: panel.isFiles ? "Relaunch" : "Force Quit"
                primary: true
                enabled: panel.running.length > 0
                onClicked: panel.accept()
            }
        }
    }
}
