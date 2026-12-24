import QtQuick
import Qt.labs.platform as Platform
import DiskUtility

// The window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Settings' MenuBar.qml). Ctrl is Command here; the
// window's own shortcuts take the keys, and DiskUtilityWindow.act runs
// each once.
Platform.MenuBar {
    id: bar

    required property var disks

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.disks.shellOpen = true
        onAboutToHide: bar.disks.shellOpen = false
        title: "Disk Utility"
        Platform.MenuItem { text: "About Disk Utility"; onTriggered: About.show("Disk Utility", "org.ambrosia.diskutility") }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.disks.menusOpen += 1
        onAboutToHide: bar.disks.menusOpen = Math.max(0, bar.disks.menusOpen - 1)
    }

    Menu {
        title: "File"
        Platform.Menu {
            title: "New Image"
            Platform.MenuItem { text: "Blank Image…"; shortcut: "Ctrl+N"; onTriggered: bar.disks.act("new", bar.disks.askImage) }
            Platform.MenuItem { text: "Image from Folder…"; shortcut: "Ctrl+Shift+N"; onTriggered: bar.disks.act("imageFromFolder", bar.disks.askImageFromFolder) }
            Platform.MenuItem {
                text: bar.disks.item ? ("Image from “" + String(bar.disks.item.name ?? "").replace(/&/g, "&&") + "”…") : "Image from Device…"
                enabled: bar.disks.item !== null && !!(bar.disks.item.block && bar.disks.item.block.path)
                onTriggered: bar.disks.act("imageFromDevice", bar.disks.askImageFromDevice)
            }
        }
        Platform.MenuItem { text: "Open Disk Image…"; shortcut: "Ctrl+Alt+O"; onTriggered: bar.disks.act("open", bar.disks.openImage) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "RAID Assistant…"; onTriggered: bar.disks.act("raid", bar.disks.askRaidAssistant) }
        Platform.MenuItem { text: "Delete RAID Set…"; enabled: bar.disks.item !== null && !bar.disks.item.system; onTriggered: bar.disks.act("deleteRaid", bar.disks.askDeleteRaid) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Run First Aid…"; shortcut: "Ctrl+Shift+F"; enabled: bar.disks.may.firstAid; onTriggered: bar.disks.act("firstAid", bar.disks.askFirstAid) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Get Info"; shortcut: "Ctrl+I"; enabled: bar.disks.may.info; onTriggered: bar.disks.act("info", bar.disks.showInfo) }
        Platform.MenuItem { text: "Save Disk Info…"; shortcut: "Ctrl+S"; enabled: bar.disks.item !== null; onTriggered: bar.disks.act("saveInfo", bar.disks.saveDiskInfo) }
        Platform.MenuItem { text: "Print…"; shortcut: "Ctrl+P"; enabled: bar.disks.item !== null; onTriggered: bar.disks.act("print", bar.disks.printDiskInfo) }
        Platform.MenuItem { text: "Encrypt…"; enabled: bar.disks.item !== null && !bar.disks.item.system; onTriggered: bar.disks.act("encrypt", bar.disks.askEncrypt) }
        Platform.MenuItem { text: "Change Password…"; enabled: bar.disks.item !== null && !!bar.disks.item.encrypted; onTriggered: bar.disks.act("changePassword", bar.disks.askChangePassword) }
        Platform.MenuItem { text: "Rename"; enabled: bar.disks.may.rename; onTriggered: bar.disks.startRename() }
        Platform.MenuItem { text: "Show in Files"; shortcut: "Ctrl+R"; enabled: bar.disks.item?.mounted ?? false; onTriggered: bar.disks.act("reveal", bar.disks.reveal) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.disks.item ? (bar.disks.may.mountLabel + " “" + String(bar.disks.item.name ?? "").replace(/&/g, "&&") + "”") : "Unmount"
            shortcut: "Ctrl+Shift+U"
            enabled: bar.disks.may.mount
            onTriggered: bar.disks.act("mount", bar.disks.toggleMount)
        }
        Platform.MenuItem {
            text: bar.disks.item ? ("Eject “" + String(bar.disks.item.name ?? "").replace(/&/g, "&&") + "”") : "Eject"
            shortcut: "Ctrl+E"
            enabled: bar.disks.may.eject
            onTriggered: bar.disks.act("eject", () => bar.disks.eject(bar.disks.chosen))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: bar.disks.act("close", bar.disks.close) }
    }
    Menu {
        id: editMenu
        title: "Edit"
        readonly property var field: (bar.disks.activeFocusItem, bar.disks.activeTextField())
        readonly property bool secret: bar.disks.isSecretField(field)
        Platform.MenuItem { text: "Undo"; shortcut: "Ctrl+Z"; enabled: editMenu.field !== null && Boolean(editMenu.field.canUndo); onTriggered: { const f = bar.disks.activeTextField(); if (f && f.canUndo) f.undo(); } }
        Platform.MenuItem { text: "Redo"; shortcut: "Ctrl+Shift+Z"; enabled: editMenu.field !== null && Boolean(editMenu.field.canRedo); onTriggered: { const f = bar.disks.activeTextField(); if (f && f.canRedo) f.redo(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Cut"; shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.disks.activeTextField(); if (f && !bar.disks.isSecretField(f) && !f.readOnly) f.cut(); } }
        Platform.MenuItem {
            text: "Copy"
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null ? (!editMenu.secret && String(editMenu.field.selectedText || "").length > 0) : (bar.disks.item !== null)
            onTriggered: {
                const f = bar.disks.activeTextField();
                if (f !== null) {
                    if (!bar.disks.isSecretField(f)) f.copy();
                } else {
                    bar.disks.act("copy", bar.disks.copySelected);
                }
            }
        }
        Platform.MenuItem { text: "Paste"; shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.disks.activeTextField(); if (f && !f.readOnly) f.paste(); } }
        Platform.MenuItem { text: "Select All"; shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.disks.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Erase…"; shortcut: "Ctrl+Shift+E"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("erase", bar.disks.askErase) }
        Platform.MenuItem { text: "Partition…"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("partition", bar.disks.askPartition) }
        Platform.MenuItem { text: "Restore…"; shortcut: "Ctrl+Shift+R"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("restore", bar.disks.askRestore) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Add APFS Volume…"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("addVolume", bar.disks.addVolume) }
        Platform.MenuItem { text: "Convert to APFS…"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("convertApfs", bar.disks.convertToApfs) }
    }
    Menu {
        title: "Images"
        Platform.MenuItem { text: "Verify…"; onTriggered: bar.disks.act("verifyImage", bar.disks.askVerifyImage) }
        Platform.MenuItem { text: "Scan Image for Restore…"; onTriggered: bar.disks.act("scanImage", bar.disks.askScanImageForRestore) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Convert…"; onTriggered: bar.disks.act("convertImage", bar.disks.askConvertImage) }
        Platform.MenuItem { text: "Resize…"; enabled: bar.disks.item !== null && !bar.disks.item.system; onTriggered: bar.disks.act("resizeImage", bar.disks.askResizeImage) }
    }
    Menu {
        title: "View"
        Platform.MenuItem { text: "Show Only Volumes"; shortcut: "Ctrl+1"; checkable: true; checked: !bar.disks.everything; onTriggered: bar.disks.act("volumes", () => bar.disks.everything = false) }
        Platform.MenuItem { text: "Show All Devices"; shortcut: "Ctrl+2"; checkable: true; checked: bar.disks.everything; onTriggered: bar.disks.act("devices", () => bar.disks.everything = true) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.disks.sidebarShown ? "Hide Sidebar" : "Show Sidebar"; shortcut: "Ctrl+Alt+S"; onTriggered: bar.disks.act("sidebar", () => bar.disks.sidebarShown = !bar.disks.sidebarShown) }
        Platform.MenuItem { text: bar.disks.snapshotsShown ? "Hide APFS Snapshots" : "Show APFS Snapshots"; shortcut: "Ctrl+Shift+S"; checkable: true; checked: bar.disks.snapshotsShown; onTriggered: bar.disks.act("snapshots", bar.disks.toggleSnapshots) }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.disks.visibility === Window.FullScreen ? "Exit Full Screen" : "Enter Full Screen"; shortcut: "Meta+Ctrl+F"; onTriggered: bar.disks.visibility === Window.FullScreen ? bar.disks.showNormal() : bar.disks.showFullScreen() }
    }
    Menu {
        title: "Window"
        Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: bar.disks.act("minimize", bar.disks.showMinimized) }
        Platform.MenuItem { text: "Zoom"; onTriggered: bar.disks.toggleZoom() }
    }
}
