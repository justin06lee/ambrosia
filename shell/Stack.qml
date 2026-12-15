import Quickshell
import Quickshell.Io
import QtQuick
import Ambrosia

// A Dock stack open on the Overlay: what Downloads shows when clicked. It
// reads the folder's items sorted by Settings.stackSort ("date", "name", or
// "kind"), lays them out in StackGrid, supports dragging files straight out
// to other apps and right-clicking for Open / Quick Look / Show in Files /
// Move to Trash.
StackGrid {
    id: stack

    // Popups.stack: { folder, edge, x, y }.
    property var request: null
    readonly property Region blurArea: Region { item: stack; radius: 22 }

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

    onOpened: index => {
        const path = items[index].path;
        Popups.close();
        Session.open(path);
    }
    onFolderOpened: {
        const folder = request.folder;
        Popups.close();
        Session.open(folder);
    }
    onItemMenuRequested: (index, gx, gy) => {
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
                        icon: FileKinds.iconFor(kind, path), spare: FileKinds.icon(kind) };
                });
                if (Settings.stackSort === "kind")
                    parsed.sort((a, b) => a.kind.localeCompare(b.kind) || a.name.localeCompare(b.name));
                stack.items = parsed;
                stack.loading = false;
            }
        }
    }
}
