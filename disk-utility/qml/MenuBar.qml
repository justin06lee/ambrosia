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
        title: qsTr("Disk Utility")
        Platform.MenuItem { text: qsTr("About Disk Utility"); onTriggered: About.show("Disk Utility", "org.ambrosia.diskutility") }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.disks.menusOpen += 1
        onAboutToHide: bar.disks.menusOpen = Math.max(0, bar.disks.menusOpen - 1)
    }

    Menu {
        title: qsTr("File")
        Platform.Menu {
            title: qsTr("New Image")
            Platform.MenuItem { text: qsTr("Blank Image…"); shortcut: "Ctrl+N"; onTriggered: bar.disks.act("new", bar.disks.askImage) }
            Platform.MenuItem { text: qsTr("Image from Folder…"); shortcut: "Ctrl+Shift+N"; onTriggered: bar.disks.act("imageFromFolder", bar.disks.askImageFromFolder) }
            Platform.MenuItem {
                text: bar.disks.item ? qsTr("Image from “%1”…").arg(String(bar.disks.item.name ?? "").replace(/&/g, "&&")) : qsTr("Image from Device…")
                enabled: bar.disks.item !== null && !!(bar.disks.item.block && bar.disks.item.block.path)
                onTriggered: bar.disks.act("imageFromDevice", bar.disks.askImageFromDevice)
            }
        }
        Platform.MenuItem { text: qsTr("Open Disk Image…"); shortcut: "Ctrl+Alt+O"; onTriggered: bar.disks.act("open", bar.disks.openImage) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("RAID Assistant…"); enabled: false; onTriggered: bar.disks.act("raid", bar.disks.askRaidAssistant) }
        Platform.MenuItem { text: qsTr("Delete RAID Set…"); enabled: false; onTriggered: bar.disks.act("deleteRaid", bar.disks.askDeleteRaid) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Run First Aid…"); shortcut: "Ctrl+Shift+F"; enabled: bar.disks.may.firstAid; onTriggered: bar.disks.act("firstAid", bar.disks.askFirstAid) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Get Info"); shortcut: "Ctrl+I"; enabled: bar.disks.may.info; onTriggered: bar.disks.act("info", bar.disks.showInfo) }
        Platform.MenuItem { text: qsTr("Save Disk Info…"); shortcut: "Ctrl+S"; enabled: bar.disks.item !== null; onTriggered: bar.disks.act("saveInfo", bar.disks.saveDiskInfo) }
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.disks.item !== null; onTriggered: bar.disks.act("print", bar.disks.printDiskInfo) }
        Platform.MenuItem { text: qsTr("Encrypt…"); enabled: bar.disks.item !== null && !bar.disks.item.system; onTriggered: bar.disks.act("encrypt", bar.disks.askEncrypt) }
        Platform.MenuItem { text: qsTr("Change Password…"); enabled: bar.disks.item !== null && !!bar.disks.item.encrypted; onTriggered: bar.disks.act("changePassword", bar.disks.askChangePassword) }
        Platform.MenuItem { text: qsTr("Rename"); enabled: bar.disks.may.rename; onTriggered: bar.disks.startRename() }
        Platform.MenuItem { text: qsTr("Show in Files"); shortcut: "Ctrl+R"; enabled: bar.disks.item?.mounted ?? false; onTriggered: bar.disks.act("reveal", bar.disks.reveal) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: bar.disks.item ? (bar.disks.may.mountLabel === "Mount" ? qsTr("Mount “%1”") : qsTr("Unmount “%1”")).arg(String(bar.disks.item.name ?? "").replace(/&/g, "&&")) : qsTr("Unmount")
            shortcut: "Ctrl+Shift+U"
            enabled: bar.disks.may.mount
            onTriggered: bar.disks.act("mount", bar.disks.toggleMount)
        }
        Platform.MenuItem {
            text: bar.disks.item ? qsTr("Eject “%1”").arg(String(bar.disks.item.name ?? "").replace(/&/g, "&&")) : qsTr("Eject")
            shortcut: "Ctrl+E"
            enabled: bar.disks.may.eject
            onTriggered: bar.disks.act("eject", () => bar.disks.eject(bar.disks.chosen))
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: bar.disks.act("close", bar.disks.close) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: (bar.disks.activeFocusItem, bar.disks.activeTextField())
        readonly property bool secret: bar.disks.isSecretField(field)
        Platform.MenuItem { text: qsTr("Undo"); shortcut: "Ctrl+Z"; enabled: editMenu.field !== null && Boolean(editMenu.field.canUndo); onTriggered: { const f = bar.disks.activeTextField(); if (f && f.canUndo) f.undo(); } }
        Platform.MenuItem { text: qsTr("Redo"); shortcut: "Ctrl+Shift+Z"; enabled: editMenu.field !== null && Boolean(editMenu.field.canRedo); onTriggered: { const f = bar.disks.activeTextField(); if (f && f.canRedo) f.redo(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); shortcut: "Ctrl+X"; enabled: editMenu.field !== null && !editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0; onTriggered: { const f = bar.disks.activeTextField(); if (f && !bar.disks.isSecretField(f) && !f.readOnly) f.cut(); } }
        Platform.MenuItem {
            text: qsTr("Copy")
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
        Platform.MenuItem { text: qsTr("Paste"); shortcut: "Ctrl+V"; enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste); onTriggered: { const f = bar.disks.activeTextField(); if (f && !f.readOnly) f.paste(); } }
        Platform.MenuItem { text: qsTr("Select All"); shortcut: "Ctrl+A"; enabled: editMenu.field !== null; onTriggered: { const f = bar.disks.activeTextField(); if (f) f.selectAll(); } }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Erase…"); shortcut: "Ctrl+Shift+E"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("erase", bar.disks.askErase) }
        Platform.MenuItem { text: qsTr("Partition…"); enabled: bar.disks.may.erase; onTriggered: bar.disks.act("partition", bar.disks.askPartition) }
        Platform.MenuItem { text: qsTr("Restore…"); shortcut: "Ctrl+Shift+R"; enabled: bar.disks.may.erase; onTriggered: bar.disks.act("restore", bar.disks.askRestore) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Add APFS Volume…"); enabled: false; onTriggered: bar.disks.act("addVolume", bar.disks.addVolume) }
        Platform.MenuItem { text: qsTr("Convert to APFS…"); enabled: false; onTriggered: bar.disks.act("convertApfs", bar.disks.convertToApfs) }
    }
    Menu {
        title: qsTr("Images")
        Platform.MenuItem { text: qsTr("Verify…"); onTriggered: bar.disks.act("verifyImage", bar.disks.askVerifyImage) }
        Platform.MenuItem { text: qsTr("Scan Image for Restore…"); onTriggered: bar.disks.act("scanImage", bar.disks.askScanImageForRestore) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Convert…"); onTriggered: bar.disks.act("convertImage", bar.disks.askConvertImage) }
        Platform.MenuItem { text: qsTr("Resize…"); onTriggered: bar.disks.act("resizeImage", bar.disks.askResizeImage) }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Show Only Volumes"); shortcut: "Ctrl+1"; checkable: true; checked: !bar.disks.everything; onTriggered: bar.disks.act("volumes", () => bar.disks.everything = false) }
        Platform.MenuItem { text: qsTr("Show All Devices"); shortcut: "Ctrl+2"; checkable: true; checked: bar.disks.everything; onTriggered: bar.disks.act("devices", () => bar.disks.everything = true) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.disks.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar"); shortcut: "Ctrl+Alt+S"; onTriggered: bar.disks.act("sidebar", () => bar.disks.sidebarShown = !bar.disks.sidebarShown) }
        Platform.MenuItem { text: bar.disks.snapshotsShown ? qsTr("Hide APFS Snapshots") : qsTr("Show APFS Snapshots"); shortcut: "Ctrl+Shift+S"; checkable: true; checked: bar.disks.snapshotsShown; onTriggered: bar.disks.act("snapshots", bar.disks.toggleSnapshots) }
        Platform.MenuSeparator {}
        // Full screen and back, as the green light and ⌃⌘F (the session's key):
        // the last of View, where a Mac has it.
        Platform.MenuItem { text: bar.disks.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.disks.visibility === Window.FullScreen ? bar.disks.showNormal() : bar.disks.showFullScreen() }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.disks.act("minimize", bar.disks.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.disks.toggleZoom() }
    }
}
