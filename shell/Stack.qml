import Quickshell
import Quickshell.Io
import QtQuick
import Ambrosia

// A Dock stack open on the Overlay: what Downloads shows when clicked.
// Switches cleanly between macOS 26's curved Fan view (StackFan) and Grid
// view (StackGrid) according to Settings.stackView ("fan", "grid", or
// "automatic": Fan for <= 9 items, Grid for > 9). Sorts by Settings.stackSort
// ("date", "name", or "kind"), supports drag-out and right-click actions.
Item {
    id: stack

    // Popups.stack: { folder, edge, x, y }.
    property var request: null
    property var items: []
    property bool loading: false

    readonly property string edge: request?.edge ?? "bottom"
    readonly property bool useFan: Settings.stackView === "fan"
        || (Settings.stackView === "automatic" && items.length <= 9)
    readonly property real anchorX: useFan ? fanView.anchorX : width / 2
    readonly property Region gridBlurArea: Region { item: gridView; radius: 22 }
    readonly property Region blurArea: useFan ? null : gridBlurArea

    implicitWidth: useFan ? fanView.implicitWidth : gridView.implicitWidth
    implicitHeight: useFan ? fanView.implicitHeight : gridView.implicitHeight

    function read() {
        if (!visible || !request) return;
        items = [];
        loading = true;
        list.running = true;
    }
    onVisibleChanged: read()
    onRequestChanged: read()

    Connections {
        target: Settings
        function onStackSortChanged() {
            if (stack.visible) stack.read();
        }
    }

    function openItem(index) {
        const item = items[index];
        if (!item) return;
        Popups.close();
        Session.open(item.path);
    }
    function openFolder() {
        const folder = request?.folder ?? "";
        Popups.close();
        if (folder) Session.open(folder);
    }
    function showItemMenu(index, gx, gy) {
        const item = items[index];
        if (!item) return;
        const p = item.path;
        Popups.openMenu(Popups.screen ?? Quickshell.screens[0], "stack-item", [
            { text: "Open", action: () => Session.open(p) },
            { text: "Quick Look", action: () => Session.quickLook(p) },
            { separator: true },
            { text: "Show in Files", action: () => Session.reveal(p) },
            { separator: true },
            { text: "Move to Trash", action: () => Session.trash([FileKinds.url(p)]) },
        ], gx, gy);
    }

    StackFan {
        id: fanView
        visible: stack.useFan
        items: stack.items
        loading: stack.loading
        edge: stack.edge
        onOpened: index => stack.openItem(index)
        onFolderOpened: stack.openFolder()
        onItemMenuRequested: (index, gx, gy) => stack.showItemMenu(index, gx, gy)
    }

    StackGrid {
        id: gridView
        visible: !stack.useFan
        items: stack.items
        loading: stack.loading
        onOpened: index => stack.openItem(index)
        onFolderOpened: stack.openFolder()
        onItemMenuRequested: (index, gx, gy) => stack.showItemMenu(index, gx, gy)
    }

    // A line a thing: its kind, a tab, its name.
    Process {
        id: list
        command: ["sh", "-c",
            'cd "$1" 2>/dev/null || exit 0;'
            + ' if [ "$3" = "name" ]; then ls -1 | head -n "$2";'
            + ' else ls -t | head -n "$2"; fi'
            + ' | while IFS= read -r name; do [ -e "$name" ] || [ -L "$name" ] || continue;'
            + ' printf "%s\\t%s\\n" "$(file -b --mime-type -- "$name")" "$name"; done',
            "sh", stack.request?.folder ?? "", String(Theme.size.stack.newest), Settings.stackSort]
        stdout: StdioCollector {
            onStreamFinished: {
                const folder = stack.request?.folder ?? "";
                const parsed = text.split("\n").filter(line => line.includes("\t")).map(line => {
                    const tab = line.indexOf("\t");
                    const name = line.slice(tab + 1);
                    const kind = line.slice(0, tab);
                    const path = folder + "/" + name;
                    return { name: name, path: path, kind: kind, url: FileKinds.url(path),
                        icon: FileKinds.iconFor(kind, path), spare: FileKinds.icon(kind, path) };
                });
                if (Settings.stackSort === "kind")
                    parsed.sort((a, b) => a.kind.localeCompare(b.kind) || a.name.localeCompare(b.name));
                stack.items = parsed;
                stack.loading = false;
            }
        }
    }
}
