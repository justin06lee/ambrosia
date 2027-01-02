import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import DiskUtility
import "disks.mjs" as Logic

// Disk Utility's window, measured from macOS 27's (Look.qml): the sidebar
// of disks and volumes down its left side, the toolbar 66 tall with its
// named buttons, and what is chosen on the page. Frameless: it draws its
// own corners and lights (KWin draws the shadow; App.decorate asks for it)
// and is moved by its toolbar and resized by its edges. Disks reads
// UDisks2 and does what is asked; what is listed, said and allowed is
// disks.mjs's.
Window {
    id: win

    // Every device, or only volumes; the disks shut in the sidebar; the
    // key of what is chosen.
    property bool everything: false
    property bool sidebarShown: true
    property real sidebarWidth: Look.sidebarWidth
    property bool snapshotsShown: false
    property var snapshotsList: []
    function refreshSnapshots() {
        const mounts = item && item.block && Array.isArray(item.block.mounts) ? item.block.mounts : [];
        snapshotsList = (snapshotsShown && mounts.length > 0) ? Array.from(Disks.listSnapshots(mounts[0])) : [];
    }
    function toggleSnapshots() {
        snapshotsShown = !snapshotsShown;
        refreshSnapshots();
    }
    onChosenChanged: if (snapshotsShown) refreshSnapshots()
    property var collapsed: []
    property string chosen: ""
    // A disk image just opened: chosen once it shows.
    property string wanted: ""
    // The key of the volume whose name is being changed in the sidebar.
    property string renaming: ""
    signal infoRequested(string key)

    readonly property var all: Logic.model(Array.from(Disks.blocks), Array.from(Disks.drives))
    readonly property var sections: Logic.sidebar(all, everything, collapsed)
    readonly property var item: Logic.find(all, chosen)
    readonly property var told: Logic.page(all, item, Disks.system)
    readonly property var may: Logic.can(all, item, Disks.checkable)
    readonly property string iconOf: told?.icon ?? "internal"

    // A window keeps its active look while one of its menus is open, as on
    // a Mac; --active draws it active for grabs.
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml).
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    onActiveChanged: if (active) menusOpen = 0
    function generateStrongPassword() { return App.generateStrongPassword(); }

    // What is chosen is always something listed: when it goes (ejected, or
    // a disk's own row not listed among volumes), the first that is.
    function settle() {
        if (!Disks.ready)
            return;
        const keys = Logic.keys(Logic.sidebar(all, everything, []));
        if (wanted !== "") {
            const disk = Logic.find(all, wanted);
            if (disk) {
                const first = disk.kind === "disk" && disk.volumes.length > 0 ? disk.volumes[0].key : disk.key;
                wanted = "";
                chosen = keys.includes(first) ? first : disk.key;
                collapsed = collapsed.filter(key => key !== disk.key);
            }
        }
        if (chosen !== "" && keys.includes(chosen))
            return;
        // A disk chosen, then only volumes listed: its first volume.
        const was = Logic.find(all, chosen);
        if (was && was.kind === "disk" && was.volumes.length > 0 && keys.includes(was.volumes[0].key)) {
            chosen = was.volumes[0].key;
            return;
        }
        chosen = Logic.first(all, everything);
    }
    onAllChanged: settle()
    onEverythingChanged: {
        if (remembers && ready)
            kept.everything = everything;
        settle();
    }

    function choose(key) {
        chosen = key;
        takeKeys();
    }
    function toggleShut(key) {
        collapsed = collapsed.includes(key) ? collapsed.filter(entry => entry !== key) : collapsed.concat([key]);
        // What was chosen under a disk now shut: the disk.
        if (!Logic.keys(sections).includes(chosen))
            chosen = key;
    }
    function move(by) {
        const keys = Logic.keys(sections);
        if (keys.length === 0)
            return;
        const at = keys.indexOf(chosen);
        chosen = keys[Math.max(0, Math.min(keys.length - 1, at < 0 ? 0 : at + by))];
    }
    function nameOf(thing) {
        return thing?.name ?? "";
    }
    function deviceOf(thing) {
        return String(thing?.block?.device ?? "").replace(/^\/dev\//, "");
    }

    function toggleMount() {
        if (!item || !may.mount)
            return;
        if (may.mountLabel === "Unmount") {
            Disks.unmount(Logic.mountedOn(all, item), Logic.unlockedOn(all, item));
            return;
        }
        const parts = item.kind === "disk" ? item.volumes : [item];
        const open = parts.filter(part => !part.locked && !part.mounted && part.fs.filesystem).map(part => part.fs.path);
        if (open.length > 0)
            Disks.mount(open);
        // An encrypted one asks for its password, one at a time.
        const locked = parts.find(part => part.locked);
        if (locked)
            sheets.askPassword(iconOf, locked.name, (password) => Disks.unlock(locked.block.path, password));
    }
    function eject(key) {
        const disk = Logic.diskOf(all, Logic.find(all, key));
        if (!disk || !disk.block || disk.section === "internal" || disk.system)
            return;
        const how = disk.section === "image" ? "loop" : disk.drive?.canPowerOff ? "off" : disk.drive?.ejectable ? "eject" : "";
        Disks.eject(Logic.mountedOn(all, disk), Logic.unlockedOn(all, disk), disk.block.path, disk.drive?.path ?? "", how);
    }
    function reveal() {
        const parts = !item ? [] : item.kind === "disk" ? item.volumes : [item];
        const mounted = parts.find(part => part.mounted);
        if (mounted)
            App.reveal(mounted.mountPoint);
    }
    function showInfo() {
        if (item)
            infoRequested(chosen);
    }
    function localizeInfoValue(text) {
        if (!text) return "";
        const s = String(text);
        if (s === "Zero KB") return qsTr("Zero KB");
        if (s === "1 byte") return qsTr("1 byte");
        const bm = /^(\d+) bytes$/.exec(s);
        if (bm) return qsTr("%1 bytes").arg(bm[1]);
        if (s === "Logical Volume" || s === "Disk Image" || s === "Disk Image Volume")
            return qsTr(s);
        const m = s.match(/^(.+?)\s+(Internal|External)\s+Physical\s+(Disk|Volume)$/);
        if (m) {
            const bus = qsTr(m[1]);
            if (m[2] === "Internal" && m[3] === "Disk") return qsTr("%1 Internal Physical Disk").arg(bus);
            if (m[2] === "Internal" && m[3] === "Volume") return qsTr("%1 Internal Physical Volume").arg(bus);
            if (m[2] === "External" && m[3] === "Disk") return qsTr("%1 External Physical Disk").arg(bus);
            return qsTr("%1 External Physical Volume").arg(bus);
        }
        return qsTr(s);
    }
    function copySelected() {
        if (!item)
            return;
        const lines = [item.name || qsTr("Untitled")];
        if (item.block?.device)
            lines.push(qsTr("Device:") + " " + item.block.device);
        if (item.mounted && item.mountPoint)
            lines.push(qsTr("Mount Point:") + " " + item.mountPoint);
        if (told?.kind)
            lines.push(qsTr("Type:") + " " + localizeInfoValue(told.kind));
        if (told?.capacity)
            lines.push(qsTr("Capacity:") + " " + told.capacity);
        App.copyText(lines.join("\n"));
    }
    function saveDiskInfo() {
        if (!item)
            return;
        const rows = Logic.info(all, item);
        const title = item.name || qsTr("Untitled");
        const lines = [title, "=".repeat(Math.max(8, title.length)), ""];
        for (let i = 0; i < rows.length; i++)
            lines.push(qsTr(String(rows[i][0] ?? "")) + ": " + localizeInfoValue(rows[i][1]));
        const safe = title.replace(/[\/\\:*?"<>|]/g, "-").trim() || qsTr("Disk");
        App.saveTextFile(qsTr("%1 Info").arg(safe) + ".txt", lines.join("\n") + "\n");
    }
    function printDiskInfo() {
        if (!item)
            return;
        const rows = Logic.info(all, item).map(pair => [qsTr(String(pair[0] ?? "")), localizeInfoValue(pair[1])]);
        const title = qsTr("%1 — Disk Utility Info").arg(item.name || qsTr("Untitled"));
        const parts = [];
        if (item.block?.device)
            parts.push(item.block.device);
        if (told?.kind)
            parts.push(localizeInfoValue(told.kind));
        if (told?.capacity)
            parts.push(told.capacity);
        const subtitle = parts.join(" · ");
        Printing.show({
            title: title,
            make: (file, size) => App.makePrintPdf(title, subtitle, rows, file, size)
        }, win);
    }
    function openImage() {
        pendingImageOp = "";
        App.chooseImage();
    }

    function startRename() {
        if (item && may.rename && sheets.mode === "")
            renaming = chosen;
    }
    // What was typed, or "" to leave the name as it is.
    function rename(key, typed) {
        if (renaming !== key)
            return;
        renaming = "";
        takeKeys();
        const thing = Logic.find(all, key);
        if (!thing || thing.kind !== "volume")
            return;
        const label = Logic.labelFor(thing.fs.type, typed);
        if (label === "" || label === thing.fs.label)
            return;
        renamed = thing.name;
        Disks.rename(thing.fs.path, thing.mounted, label);
    }
    property string renamed: ""

    // File ▸ New Image ▸ Blank Image…: where and what, then the making.
    function askImage() {
        if (sheets.mode !== "")
            return;
        pendingFolderOp = "";
        renaming = "";
        const fmts = Logic.eraseFormats(Disks.formats);
        createImageSheet.open(fmts, (cfg) => {
            const matched = fmts.find(e => e.name === cfg.format || e.type === cfg.format);
            const format = matched ? matched.type : (cfg.format || "ext4");
            const scheme = cfg.partitions.indexOf("GUID") >= 0 ? "gpt" : cfg.partitions.indexOf("Apple") >= 0 ? "dos" : "";
            const file = cfg.name + ".img";
            const places = App.places();
            const homePlace = places.find(p => p.path && p.path.length > 0);
            const path = (homePlace ? homePlace.path : "/tmp") + "/" + file;
            if (cfg.encryption && cfg.encryption !== "None") {
                passwordEntrySheet.open(cfg.name || "Untitled", (pw) => makeImage(path, file, cfg.bytes, format, cfg.name, scheme, pw));
            } else {
                makeImage(path, file, cfg.bytes, format, cfg.name, scheme, "");
            }
        });
    }
    function makeImage(path, file, bytes, format, name, scheme, passphrase) {
        const pw = passphrase || "";
        const open = Array.from(Disks.blocks).some(block => block.loop && block.backingFile === path);
        if (open) {
            sheets.ask("image", qsTr("“%1” can’t be replaced because it is open.").arg(file), qsTr("Eject the disk image, then try again."),
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], () => sheets.backToImage());
            return;
        }
        const go = () => {
            sheets.progress("image", qsTr("Creating “%1”").arg(file), "", "");
            sheets.say(qsTr("Creating “%1”").arg(file));
            if (pw !== "")
                sheets.say(qsTr("Encryption: LUKS2."));
            if (scheme !== "")
                sheets.say(qsTr("Creating the partition map."));
            sheets.say(qsTr("Formatting as %1.").arg(Logic.eraseFormats(Disks.formats).find(entry => entry.type === format)?.name ?? format));
            Disks.newImage(path, bytes, format, name, scheme, pw);
        };
        if (!App.exists(path)) {
            go();
            return;
        }
        sheets.ask("image", qsTr("“%1” already exists. Do you want to replace it?").arg(file),
            qsTr("A file with the same name already exists in “%1”. Replacing it will overwrite its current contents.").arg(App.folderName(path.replace(/\/[^/]*$/, "") || "/")),
            [{ text: qsTr("Cancel"), role: "cancel", cancel: true }, { text: qsTr("Replace"), role: "replace", primary: true }],
            (role) => role === "replace" ? go() : sheets.backToImage());
    }

    function askFirstAid() {
        if (!item || !may.firstAid)
            return;
        sheets.ask(iconOf, qsTr("Run First Aid on “%1”?").arg(item.name),
            qsTr("First Aid will check the volume for errors. It will then repair the volume if necessary."),
            [{ text: qsTr("Cancel"), role: "cancel", cancel: true }, { text: qsTr("Run"), role: "run", primary: true }],
            (role) => {
                if (role === "run")
                    runFirstAid();
            });
    }
    function runFirstAid() {
        const volume = item;
        if (!volume || volume.kind !== "volume")
            return;
        sheets.progress(iconOf, qsTr("Running First Aid on “%1”").arg(volume.name), "", "");
        sheets.say(qsTr("Running First Aid on “%1” (%2)").arg(volume.name).arg(deviceOf(volume)));
        Disks.firstAid(volume.fs.path, volume.mounted);
    }
    function askEncrypt() {
        if (!item) return;
        const thing = item;
        if (Logic.encryptedBlockPath(thing) !== "") {
            sheets.ask(iconOf, qsTr("“%1” is already encrypted.").arg(thing.name),
                qsTr("You can update its encryption password using Change Password."),
                [{ text: qsTr("Cancel"), role: "cancel", cancel: true }, { text: qsTr("Change Password…"), role: "change", primary: true }],
                (role) => { if (role === "change") askChangePassword(); });
            return;
        }
        if (!may.erase || !thing.block || !thing.block.path) {
            sheets.ask(iconOf, qsTr("“%1” can’t be encrypted.").arg(thing.name),
                qsTr("System volumes and read-only media cannot be reformatted as encrypted."),
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
            return;
        }
        sheets.ask(iconOf, qsTr("Erase and encrypt “%1” with LUKS2?").arg(thing.name),
            qsTr("Linux LUKS2 encryption requires erasing “%1” and creating a new encrypted volume. Back up any files you want to keep before continuing.").arg(thing.name),
            [{ text: qsTr("Cancel"), role: "cancel", cancel: true }, { text: qsTr("Continue…"), role: "continue", primary: true }],
            (role) => {
                if (role !== "continue")
                    return;
                passwordEntrySheet.open(thing.name, (pw) => {
                    const fmt = (thing.kind === "volume" && thing.fs && ["ext4", "btrfs", "xfs"].includes(thing.fs.type)) ? thing.fs.type : "ext4";
                    const scheme = thing.kind === "disk" ? "gpt" : "";
                    sheets.progress(iconOf, qsTr("Encrypting “%1”").arg(thing.name), "", "");
                    sheets.say(qsTr("Erasing “%1” (%2) with LUKS2 encryption (%3).").arg(thing.name).arg(deviceOf(thing)).arg(fmt));
                    Disks.erase(thing.block.path, Logic.mountedOn(all, thing), Logic.unlockedOn(all, thing), fmt, thing.name, scheme, 0, pw);
                });
            });
    }
    function askChangePassword() {
        if (!item) return;
        const thing = item;
        const encPath = Logic.encryptedBlockPath(thing);
        if (encPath === "") {
            sheets.ask(iconOf, qsTr("“%1” isn’t encrypted.").arg(thing.name),
                qsTr("Only LUKS encrypted volumes have a passphrase that can be changed."),
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
            return;
        }
        changePasswordSheet.open(thing.name, (oldPw, newPw) => {
            sheets.progress(iconOf, qsTr("Changing password for “%1”").arg(thing.name), "", "");
            sheets.say(qsTr("Updating LUKS passphrase for “%1” (%2)…").arg(thing.name).arg(deviceOf(thing)));
            Disks.changePassphrase(encPath, oldPw, newPw);
        });
    }
    function isAttachedImage(path) {
        const clean = String(path || "").replace(/\/+$/, "");
        if (clean === "")
            return false;
        const blocks = Disks.blocks || [];
        for (let i = 0; i < blocks.length; i++) {
            const b = blocks[i];
            if (b && b.loop && b.backingFile && String(b.backingFile).replace(/\/+$/, "") === clean)
                return true;
        }
        return false;
    }
    function warnAttachedResize(name) {
        sheets.ask(iconOf, qsTr("Eject “%1” before resizing.").arg(name),
            qsTr("An attached disk image can’t be resized while it is open. Eject it from the sidebar and try again."),
            [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    function askResizeImage() {
        const backing = item ? Logic.backingPathOf(all, item) : "";
        if (backing !== "") {
            warnAttachedResize(item ? item.name : (App.folderName(backing) || backing));
            return;
        }
        pendingImageOp = "resizeImage";
        App.chooseImage();
    }
    function runResizeImageSheet(imagePath, knownBytes, labelName) {
        const bytes = knownBytes > 0 ? knownBytes : App.fileSize(imagePath);
        let unit = "GB";
        let div = 1e9;
        if (bytes > 0) {
            if (bytes >= 1e12) { unit = "TB"; div = 1e12; }
            else if (bytes >= 1e9) { unit = "GB"; div = 1e9; }
            else if (bytes >= 1e6) { unit = "MB"; div = 1e6; }
            else { unit = "KB"; div = 1e3; }
        }
        const curText = bytes > 0 ? (bytes / div).toFixed(2).replace(/\.?0+$/, "") : "";
        resizeImageSheet.open(curText, unit, (sizeVal, chosenUnit) => {
            const targetBytes = Logic.resizeBytes(sizeVal, chosenUnit);
            sheets.progress(iconOf, qsTr("Resizing “%1”").arg(labelName || App.folderName(imagePath)), "", "");
            Disks.resizeImage(imagePath, targetBytes);
        }, bytes);
    }
    function askPartition() {
        if (!item || !may.erase)
            return;
        const thing = item;
        const totalBytes = thing.block && thing.block.size ? thing.block.size : 500e9;
        const sizeGB = totalBytes / 1e9;
        const sizeStr = Logic.sizeText(totalBytes);
        const parts = (thing.parts && thing.parts.length > 0)
            ? thing.parts.map(p => ({ name: p.name || "Untitled", format: p.fs && p.fs.type ? p.fs.type : "ext4", sizeGB: (p.block ? p.block.size : 100e9) / 1e9, usedGB: 0 }))
            : [{ name: thing.name || "Untitled", format: "ext4", sizeGB: sizeGB, usedGB: 0 }];
        partitionSheet.open(iconOf, thing.name, thing.name, "GUID Partition Map", sizeStr, sizeGB, parts, (next) => {
            const scheme = thing.block && thing.block.table === "dos" ? "dos" : "gpt";
            const specs = Logic.partitionSpecs(next, totalBytes, scheme);
            if (!thing.block || !thing.block.path || specs.length === 0) {
                sheets.ask(iconOf, qsTr("Couldn’t partition “%1”.").arg(thing.name), qsTr("No valid partition table target or layout."),
                    [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                return;
            }
            sheets.progress(iconOf, qsTr("Partitioning “%1”").arg(thing.name), qsTr("Partition process is complete."), qsTr("Click Done to continue."));
            Disks.partition(thing.block.path, Logic.mountedOn(all, thing), Logic.unlockedOn(all, thing), scheme, specs);
        });
    }
    function addVolume() {
        if (!item)
            return;
        sheets.ask(iconOf, qsTr("APFS volumes are not available."),
            qsTr("Adding APFS volumes is not supported on Linux. Use Partition to create or resize Linux partitions."),
            [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    function convertToApfs() {
        if (!item)
            return;
        sheets.ask(iconOf, qsTr("Converting to APFS is not available."),
            qsTr("Converting a volume to Apple File System (APFS) is not supported on Linux."),
            [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    function askRestore() {
        if (!item || !may.erase || !item.block)
            return;
        const thing = item;
        const volumes = [];
        for (const disk of (all && Array.isArray(all.disks) ? all.disks : [])) {
            for (const vol of (disk.volumes || []))
                volumes.push(vol);
        }
        const sources = volumes
            .filter(entry => entry.kind === "volume" && entry.block && entry.block.path && !Logic.blocksOverlap(all, entry, thing))
            .map(entry => ({ text: entry.name, value: entry.block.path }));
        restoreSheet.onPickImage = () => {
            pendingImageOp = "restoreSource";
            App.chooseImage();
        };
        restoreSheet.open(iconOf, thing.name, sources, (from, toNew) => {
            const srcPath = typeof from === "object" && from !== null ? (from.value || from.text || "") : String(from || "");
            if (srcPath === "" || srcPath === "No volumes available") {
                sheets.ask(iconOf, qsTr("No restore source selected."), qsTr("Choose a volume or click Image… to pick a disk image."),
                    [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
                return;
            }
            sheets.progress(iconOf, qsTr("Restoring “%1”").arg(thing.name), qsTr("Restore process is complete."), qsTr("Click Done to continue."));
            sheets.say(qsTr("Restoring from %1 to “%2”.").arg(srcPath).arg(thing.name));
            Disks.restore(thing.block.path, Logic.mountedOn(all, thing), Logic.unlockedOn(all, thing), srcPath);
        });
    }
    function askImageFromDevice() {
        if (!item || !item.block || !item.block.path)
            return;
        pendingFolderOp = "imageFromDevice";
        const places = App.places();
        App.chooseFolder(places.length > 0 ? places[0].path : "");
    }
    function askRaidAssistant() {
        sheets.ask(iconOf, qsTr("RAID Assistant is not available."),
            qsTr("Creating software RAID sets is not supported in Disk Utility."),
            [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    function askDeleteRaid() {
        sheets.ask(iconOf, qsTr("Deleting RAID sets is not available."),
            qsTr("Managing software RAID sets is not supported in Disk Utility."),
            [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
    }
    property string pendingFolderOp: ""
    property string pendingImageOp: ""

    function askImageFromFolder() {
        pendingFolderOp = "imageFromFolder";
        const places = App.places();
        App.chooseFolder(places.length > 0 ? places[0].path : "");
    }
    function runImageFromFolderSheet(folderPath) {
        imageFromFolderSheet.open(folderPath, (cfg) => {
            const target = Logic.imageOutputPath(cfg.folder, cfg.imageFormat, false);
            sheets.progress(iconOf, qsTr("Creating Disk Image from “%1”").arg(App.folderName(cfg.folder)), qsTr("Disk image created."), qsTr("Click Done to continue."));
            sheets.say(qsTr("Source: %1").arg(cfg.folder));
            sheets.say(qsTr("Destination: %1 (%2)").arg(target).arg(cfg.imageFormat));
            Disks.imageFromFolder(cfg.folder, target, cfg.imageFormat);
        });
    }
    function askConvertImage() {
        const backing = Logic.backingPathOf(all, item);
        if (backing !== "") {
            runConvertSheet(backing);
            return;
        }
        pendingImageOp = "convert";
        App.chooseImage();
    }
    function askVerifyImage() {
        const backing = Logic.backingPathOf(all, item);
        if (backing !== "") {
            runVerifyImage(backing, false);
            return;
        }
        pendingImageOp = "verify";
        App.chooseImage();
    }
    function askScanImageForRestore() {
        const backing = Logic.backingPathOf(all, item);
        if (backing !== "") {
            runVerifyImage(backing, true);
            return;
        }
        pendingImageOp = "scanRestore";
        App.chooseImage();
    }
    function runVerifyImage(sourcePath, scanForRestore) {
        const name = App.folderName(sourcePath) || sourcePath;
        sheets.progress(
            iconOf,
            scanForRestore ? qsTr("Scanning “%1” for Restore").arg(name) : qsTr("Verifying “%1”").arg(name),
            scanForRestore ? qsTr("Scan complete.") : qsTr("Image verified."),
            qsTr("Click Done to continue.")
        );
        sheets.say(qsTr("Image: %1").arg(sourcePath));
        Disks.verifyImage(sourcePath, scanForRestore);
    }
    function runConvertSheet(sourcePath) {
        imageFromFolderSheet.open(sourcePath, (cfg) => {
            const target = Logic.imageOutputPath(sourcePath, cfg.imageFormat, true);
            sheets.progress(iconOf, qsTr("Converting Disk Image"), qsTr("Disk image converted."), qsTr("Click Done to continue."));
            sheets.say(qsTr("Source: %1").arg(sourcePath));
            sheets.say(qsTr("Destination: %1 (%2)").arg(target).arg(cfg.imageFormat));
            Disks.convertImage(sourcePath, target, cfg.imageFormat);
        });
    }
    function askErase() {
        if (!item || !may.erase)
            return;
        const thing = item;
        const whole = thing.kind === "disk";
        const fmts = Logic.eraseFormatsWithEncrypted(Disks.formats);
        eraseSheet.open(thing.name, whole, fmts, whole ? "" : thing.fs.type, (name, fmtName, schemeName, secLevel) => {
            const norm = Logic.normalizeEraseFormat(fmtName, Disks.formats);
            const format = norm.format;
            const scheme = whole ? (schemeName === "Master Boot Record" ? "dos" : "gpt") : "";
            const runErase = (passphrase) => {
                const effName = name !== "" ? name : qsTr("Untitled");
                sheets.progress(iconOf, qsTr("Erasing “%1” and creating “%2”").arg(thing.name).arg(effName), "", "");
                sheets.say(qsTr("Erasing “%1” (%2) and creating “%3”").arg(thing.name).arg(deviceOf(thing)).arg(effName));
                if (secLevel > 0)
                    sheets.say(qsTr("Security level: zero-overwrite (pass %1).").arg(secLevel));
                if (passphrase !== "")
                    sheets.say(qsTr("Encryption: LUKS2."));
                if (Logic.mountedOn(all, thing).length > 0)
                    sheets.say(qsTr("Unmounting disk."));
                if (scheme !== "")
                    sheets.say(qsTr("Creating the partition map."));
                sheets.say(qsTr("Formatting as %1.").arg(fmtName || format));
                Disks.erase(thing.block.path, Logic.mountedOn(all, thing), Logic.unlockedOn(all, thing), format, name, scheme, secLevel, passphrase);
            };
            if (norm.encrypted) {
                passwordEntrySheet.open(name !== "" ? name : thing.name, (pw) => runErase(pw));
            } else {
                runErase("");
            }
        });
    }

    Connections {
        target: Disks
        function onFirstAidLine(line) {
            sheets.say(line);
        }
        function onFirstAidDone(ok, code, detail) {
            if (detail !== "")
                sheets.say(detail);
            sheets.finish(ok, ok ? qsTr("First Aid process is complete.") : qsTr("First Aid process has failed."),
                ok ? qsTr("Click Done to continue.")
                   : code === "busy" ? qsTr("The volume couldn’t be unmounted because it is in use. Quit the apps using it and try again.")
                   : code === "dismissed" || code === "denied" ? qsTr("First Aid needs an administrator’s leave to check this volume.")
                   : qsTr("If possible back up the data on this volume. Click Done to continue."));
        }
        function onEraseDone(ok, code, detail) {
            if (!ok && code === "dismissed") {
                sheets.close();
                return;
            }
            if (detail !== "")
                sheets.say(detail);
            sheets.say(ok ? qsTr("Operation successful.") : qsTr("Operation failed."));
            sheets.finish(ok, ok ? qsTr("Erase process is complete.") : qsTr("Erase process has failed."),
                ok ? qsTr("Click Done to continue.")
                   : code === "busy" ? qsTr("The disk couldn’t be unmounted because it is in use. Quit the apps using it and try again.")
                   : qsTr("Click Done to continue."));
        }
        function onRenameDone(ok, code, detail) {
            if (ok || code === "dismissed")
                return;
            sheets.ask(win.iconOf, code === "busy" ? qsTr("“%1” couldn’t be renamed because one or more apps may be using it.").arg(win.renamed) : qsTr("“%1” couldn’t be renamed.").arg(win.renamed),
                code === "busy" ? qsTr("Quit the apps using it and try again.") : detail,
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
        }
        function onImageDone(ok, step, code, detail) {
            if (sheets.mode !== "progress")
                return;
            if (!ok && code === "dismissed") {
                sheets.close();
                return;
            }
            if (detail !== "")
                sheets.say(detail);
            sheets.say(ok ? qsTr("Operation successful.") : qsTr("Operation failed."));
            sheets.finish(ok, ok ? qsTr("Operation successful.") : qsTr("Operation failed."),
                ok ? qsTr("Click Done to continue.")
                   : step === "file" ? qsTr("The disk image’s file couldn’t be made there.")
                   : code === "denied" ? qsTr("Opening a disk image needs an administrator’s leave.")
                   : qsTr("Click Done to continue."));
        }
        function onUnlockDone(block, ok, code, detail) {
            if (sheets.mode !== "unlock")
                return;
            if (ok || code === "dismissed")
                sheets.close();
            else
                sheets.wrongPassword();
        }
        function onChangePasswordDone(ok, code, detail) {
            if (sheets.mode !== "progress")
                return;
            if (!ok && code === "dismissed") {
                sheets.close();
                return;
            }
            if (detail !== "")
                sheets.say(detail);
            sheets.say(ok ? qsTr("Passphrase changed successfully.") : qsTr("Operation failed."));
            sheets.finish(ok, ok ? qsTr("Password changed.") : qsTr("Couldn’t change password."),
                ok ? qsTr("Click Done to continue.")
                   : code === "denied" ? qsTr("Changing a volume’s passphrase needs an administrator’s leave.")
                   : (detail !== "" ? detail : qsTr("Check that your old password is correct and try again.")));
        }
        function onFailed(what, code, detail) {
            const name = win.nameOf(win.item);
            const title = what === "unmount" || what === "eject"
                ? (code === "busy"
                    ? (what === "eject" ? qsTr("“%1” couldn’t be ejected because one or more apps may be using it.").arg(name) : qsTr("“%1” couldn’t be unmounted because one or more apps may be using it.").arg(name))
                    : (what === "eject" ? qsTr("“%1” couldn’t be ejected.").arg(name) : qsTr("“%1” couldn’t be unmounted.").arg(name)))
                : what === "mount" ? qsTr("“%1” couldn’t be mounted.").arg(name)
                : qsTr("The disk image couldn’t be opened.");
            sheets.ask(win.iconOf, title, code === "busy" ? qsTr("Quit the apps using it and try again.") : detail,
                [{ text: qsTr("OK"), role: "ok", primary: true, cancel: true }], null);
        }
        function onImageOpLine(line) {
            sheets.say(line);
        }
        function onImageOpDone(ok, detail) {
            if (!ok && detail !== "")
                sheets.say(detail);
            sheets.finish(ok, ok ? qsTr("Operation successful.") : qsTr("Operation failed."), ok ? qsTr("Click Done to continue.") : detail);
        }
        function onAttached(block) {
            win.wanted = block;
            win.settle();
        }
    }
    Connections {
        target: App
        function onImageChosen(file) {
            const p = App.localPath(file);
            if (win.pendingImageOp === "resizeImage") {
                win.pendingImageOp = "";
                if (p !== "") {
                    const name = App.folderName(p) || p;
                    if (win.isAttachedImage(p))
                        win.warnAttachedResize(name);
                    else
                        win.runResizeImageSheet(p, App.fileSize(p), name);
                }
                return;
            }
            if (win.pendingImageOp === "convert") {
                win.pendingImageOp = "";
                if (p !== "")
                    win.runConvertSheet(p);
                return;
            }
            if (win.pendingImageOp === "verify" || win.pendingImageOp === "scanRestore") {
                const isScan = win.pendingImageOp === "scanRestore";
                win.pendingImageOp = "";
                if (p !== "")
                    win.runVerifyImage(p, isScan);
                return;
            }
            if (win.pendingImageOp === "restoreSource") {
                win.pendingImageOp = "";
                if (p !== "") {
                    const entry = { text: App.folderName(p) || p, value: p };
                    restoreSheet.sourceOptions = [entry].concat(restoreSheet.sourceOptions.filter(x => x !== "No volumes available"));
                    restoreSheet.selectedSource = entry;
                }
                return;
            }
            if (p !== "")
                Disks.attach(file);
        }
        function onFolderChosen(path) {
            if (win.pendingFolderOp === "imageFromFolder") {
                win.pendingFolderOp = "";
                if (path !== "")
                    win.runImageFromFolderSheet(path);
                return;
            }
            if (win.pendingFolderOp === "imageFromDevice") {
                win.pendingFolderOp = "";
                if (path !== "" && win.item && win.item.block && win.item.block.path) {
                    const target = Logic.deviceImagePath(path, win.item.name);
                    sheets.progress(win.iconOf, qsTr("Creating Disk Image from “%1”").arg(win.item.name), qsTr("Disk image created."), qsTr("Click Done to continue."));
                    sheets.say(qsTr("Source: %1").arg(win.item.block.path));
                    sheets.say(qsTr("Destination: %1").arg(target));
                    Disks.imageFromDevice(win.item.block.path, target);
                }
                return;
            }
            if (path !== "")
                sheets.folderChosen(path);
        }
    }

    // A key that is also a menu item's shortcut is handed to one of the two
    // in turn, the window's own marked ambiguous: either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }
    function takeKeys() {
        if (sheets.mode === "")
            keys.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }
    function keyPressed(event) {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Period) {
            if (renaming !== "") renaming = "";
            else if (snapshotsShown) snapshotsShown = false;
            else return;
            event.accepted = true;
            return;
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
            return;
        const row = Logic.keys(sections).includes(chosen) ? sections.reduce((found, section) => found ?? section.rows.find(entry => entry.key === chosen), undefined) : undefined;
        switch (event.key) {
        case Qt.Key_Up: move(-1); break;
        case Qt.Key_Down: move(1); break;
        case Qt.Key_Return: case Qt.Key_Enter:
            if (!may.rename)
                return;
            startRename();
            break;
        case Qt.Key_Home: move(-1000); break;
        case Qt.Key_End: move(1000); break;
        case Qt.Key_Left:
            if (row && row.children && !row.shut) toggleShut(chosen);
            break;
        case Qt.Key_Right:
            if (row && row.children && row.shut) toggleShut(chosen);
            break;
        case Qt.Key_Escape:
            if (renaming !== "") renaming = "";
            else if (snapshotsShown) snapshotsShown = false;
            else return;
            break;
        default:
            return;
        }
        event.accepted = true;
    }

    width: Look.width
    height: Math.min(Look.height, Screen.height - 150)
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: qsTr("Disk Utility")

    readonly property Appearance appearance: Appearance {}
    MenuBar { disks: win }

    // What is kept from one launch to the next (not for grabs, which ask
    // for what they show).
    Settings {
        id: kept
        category: "window"
        property bool everything: false
        property bool sidebar: true
        property real sidebarWidth: Look.sidebarWidth
    }
    readonly property bool remembers: App.show === "" && !App.all && App.sheet === ""
    property bool ready: false
    onSidebarShownChanged: if (remembers && ready) kept.sidebar = sidebarShown
    onSidebarWidthChanged: if (remembers && ready) kept.sidebarWidth = sidebarWidth
    property bool grabbed: false
    // For grabs: the device asked for, and a sheet over it, once the disks
    // are read.
    function stage() {
        if (grabbed || remembers || !Disks.ready)
            return;
        grabbed = true;
        if (App.show !== "") {
            const key = Logic.keyOf(all, App.show, App.all);
            if (key !== "")
                chosen = key;
        }
        if (App.sheet === "erase")
            askErase();
        else if (App.sheet === "image")
            askImage();
        else if (App.sheet === "rename")
            startRename();
        else if (App.sheet === "firstaid") {
            if (may.firstAid)
                askFirstAid();
            else if (item)
                sheets.ask(iconOf, qsTr("Run First Aid on “%1”?").arg(item.name),
                    qsTr("First Aid will check the volume for errors. It will then repair the volume if necessary."),
                    [{ text: qsTr("Cancel"), role: "cancel", cancel: true }, { text: qsTr("Run"), role: "run", primary: true }], null);
        }
        else if (App.sheet === "info")
            showInfo();
    }
    Connections {
        target: Disks
        function onChanged() {
            Qt.callLater(win.stage);
        }
        function onToolsChanged() {
            Qt.callLater(win.stage);
        }
    }

    Component.onCompleted: {
        if (remembers) {
            everything = kept.everything;
            sidebarShown = kept.sidebar;
            sidebarWidth = Math.max(Look.sidebarMinWidth, Math.min(Look.sidebarMaxWidth, kept.sidebarWidth));
        } else {
            everything = App.all;
        }
        ready = true;
        settle();
        takeKeys();
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            if (App.sheet !== "info")
                Qt.callLater(App.shown, win);
        }
    }
    // The room on a volume changes without a word from UDisks2: looked at
    // again while the window shows.
    Timer {
        interval: 5000
        repeat: true
        running: win.visible && win.visibility !== Window.Minimized
        onTriggered: Disks.refresh()
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", Qt.quit); onActivatedAmbiguously: win.act("quit", Qt.quit) }
    Shortcut { sequences: ["Ctrl+N", "Meta+N"]; onActivated: win.act("new", win.askImage); onActivatedAmbiguously: win.act("new", win.askImage) }
    Shortcut { sequences: ["Ctrl+Shift+N", "Meta+Shift+N"]; onActivated: win.act("imageFromFolder", win.askImageFromFolder); onActivatedAmbiguously: win.act("imageFromFolder", win.askImageFromFolder) }
    Shortcut { sequences: ["Ctrl+Shift+F", "Meta+Shift+F"]; enabled: win.may.firstAid; onActivated: win.act("firstAid", win.askFirstAid); onActivatedAmbiguously: win.act("firstAid", win.askFirstAid) }
    Shortcut { sequences: ["Ctrl+Shift+U", "Meta+Shift+U"]; enabled: win.may.mount; onActivated: win.act("mount", win.toggleMount); onActivatedAmbiguously: win.act("mount", win.toggleMount) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; enabled: win.item?.mounted ?? false; onActivated: win.act("reveal", win.reveal); onActivatedAmbiguously: win.act("reveal", win.reveal) }
    Shortcut { sequences: ["Ctrl+Alt+O", "Meta+Alt+O"]; onActivated: win.act("open", win.openImage); onActivatedAmbiguously: win.act("open", win.openImage) }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: win.act("info", win.showInfo); onActivatedAmbiguously: win.act("info", win.showInfo) }
    Shortcut { sequences: ["Ctrl+S", "Meta+S"]; enabled: win.item !== null; onActivated: win.act("saveInfo", win.saveDiskInfo); onActivatedAmbiguously: win.act("saveInfo", win.saveDiskInfo) }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; enabled: win.item !== null; onActivated: win.act("print", win.printDiskInfo); onActivatedAmbiguously: win.act("print", win.printDiskInfo) }
    Shortcut { sequences: ["Ctrl+E", "Meta+E"]; onActivated: win.act("eject", () => win.eject(win.chosen)); onActivatedAmbiguously: win.act("eject", () => win.eject(win.chosen)) }
    Shortcut { sequences: ["Ctrl+Shift+E", "Meta+Shift+E"]; onActivated: win.act("erase", win.askErase); onActivatedAmbiguously: win.act("erase", win.askErase) }
    Shortcut { sequences: ["Ctrl+Shift+R", "Meta+Shift+R"]; onActivated: win.act("restore", win.askRestore); onActivatedAmbiguously: win.act("restore", win.askRestore) }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: win.act("volumes", () => win.everything = false); onActivatedAmbiguously: win.act("volumes", () => win.everything = false) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("devices", () => win.everything = true); onActivatedAmbiguously: win.act("devices", () => win.everything = true) }
    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function isSecretField(f) {
        return !!(f && (f.echoMode === TextInput.Password || f.echoMode === TextInput.PasswordEchoOnEdit));
    }

    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && win.renaming === "" && win.item !== null; onActivated: win.act("copy", win.copySelected); onActivatedAmbiguously: win.act("copy", win.copySelected) }
    Shortcut { sequences: ["Ctrl+Alt+S", "Meta+Alt+S"]; onActivated: win.act("sidebar", () => win.sidebarShown = !win.sidebarShown); onActivatedAmbiguously: win.act("sidebar", () => win.sidebarShown = !win.sidebarShown) }
    Shortcut { sequences: ["Ctrl+Shift+S", "Meta+Shift+S"]; onActivated: win.act("snapshots", win.toggleSnapshots); onActivatedAmbiguously: win.act("snapshots", win.toggleSnapshots) }

    Item {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        Rectangle {
            z: 999
            visible: Theme.increaseContrast || Theme.showBorders
            anchors.fill: parent
            radius: win.corner
            color: "transparent"
            border.width: 1
            border.color: Look.dark ? "#9a9a9a" : "#444444"
        }

        Item {
            id: keys
            focus: true
            Keys.onPressed: (event) => win.keyPressed(event)
        }

        Sidebar {
            id: sidebar
            visible: win.sidebarShown
            anchors.left: parent.left
            height: parent.height
            window: win
        }

        // Under the toolbar, beside the sidebar: the page, cut to the
        // window's bottom corners (not when drawn off-screen, where a mask
        // draws nothing: a grab's are square).
        Item {
            id: body
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            anchors.right: parent.right
            y: Look.toolbar
            height: parent.height - Look.toolbar
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle { anchors.fill: parent; color: Look.ground }

            Column {
                visible: win.told === null
                anchors.centerIn: parent
                spacing: 6
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: qsTr("No Disks Available")
                    font.pixelSize: 17
                    font.weight: 600
                    color: Look.note
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: qsTr("No internal, external, or mounted disk images were reported.")
                    font.pixelSize: 13
                    color: Look.faint
                }
            }

            Flickable {
                id: scroller
                anchors.fill: parent
                readonly property real pageEnd: page.tableY + page.rows * Look.tableRow + 1 + Look.pad
                contentHeight: pageEnd + (win.snapshotsShown && win.told !== null ? 176 : 0)
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                DiskPage {
                    id: page
                    width: body.width
                    height: scroller.pageEnd
                    window: win
                    told: win.told
                }
                ApfsSnapshotsPane {
                    id: snapshotsPane
                    visible: win.snapshotsShown && win.told !== null
                    x: Look.pad
                    y: scroller.pageEnd + 6
                    width: Math.max(320, body.width - 2 * Look.pad)
                    height: 150
                    snapshots: win.snapshotsList
                    onAddSnapshotRequested: win.refreshSnapshots()
                    onRemoveSnapshotRequested: {
                        if (selectedIndex >= 0 && selectedIndex < win.snapshotsList.length) {
                            const next = win.snapshotsList.slice();
                            next.splice(selectedIndex, 1);
                            win.snapshotsList = next;
                            selectedIndex = -1;
                        }
                    }
                    onActionMenuRequested: win.refreshSnapshots()
                }
            }
            // Nothing to show: why.
            Label {
                visible: Disks.ready && win.told === null
                anchors.centerIn: parent
                width: Math.min(parent.width - 60, 360)
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: Disks.available ? qsTr("No disk is selected.") : qsTr("Disk Utility can’t reach the system’s disk service (UDisks2).")
                style: Theme.text.title3
                font.weight: 700
                color: Look.faint
            }
        }
        Item {
            id: bodyShape
            width: body.width
            height: body.height
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                readonly property bool rtl: frame.LayoutMirroring.enabled
                bottomLeftRadius: rtl ? Look.windowRadius : (win.sidebarShown ? 0 : Look.windowRadius)
                bottomRightRadius: rtl ? (win.sidebarShown ? 0 : Look.windowRadius) : Look.windowRadius
                color: "black"
            }
        }

        Rectangle {
            anchors.left: win.sidebarShown ? sidebar.right : parent.left
            anchors.right: parent.right
            height: Look.toolbar
            readonly property bool rtl: frame.LayoutMirroring.enabled
            topLeftRadius: rtl ? win.corner : (win.sidebarShown ? 0 : win.corner)
            topRightRadius: rtl ? (win.sidebarShown ? 0 : win.corner) : win.corner
            color: Look.toolbarFill

            // The window moves by its toolbar; two clicks zoom it.
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler {
                onTapped: win.takeKeys()
                onDoubleTapped: App.titleBarDoubleClick(win)
            }
            Rectangle {
                y: parent.height
                width: parent.width
                height: 0.5
                color: Look.toolbarHairline
            }
        }
        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        Sheets {
            id: sheets
            anchors.fill: parent
            window: win
        }
        PartitionSheet {
            id: partitionSheet
            anchors.fill: parent
            window: win
        }
        ChangePasswordSheet {
            id: changePasswordSheet
            anchors.fill: parent
            window: win
        }
        PasswordEntrySheet {
            id: passwordEntrySheet
            anchors.fill: parent
            window: win
        }
        ResizeImageSheet {
            id: resizeImageSheet
            anchors.fill: parent
            window: win
        }
        AddApfsVolumeSheet {
            id: addApfsVolumeSheet
            anchors.fill: parent
            window: win
        }
        ConvertToApfsSheet {
            id: convertToApfsSheet
            anchors.fill: parent
            window: win
        }
        EraseSheet {
            id: eraseSheet
            anchors.fill: parent
            window: win
        }
        RaidAssistantSheet {
            id: raidAssistantSheet
            anchors.fill: parent
            window: win
        }
        RaidDeleteSheet {
            id: raidDeleteSheet
            anchors.fill: parent
            window: win
        }
        RestoreSheet {
            id: restoreSheet
            objectName: "diskUtilityRestoreSheet"
            anchors.fill: parent
            window: win
        }
        CreateImageSheet {
            id: createImageSheet
            anchors.fill: parent
            window: win
        }
        ImageFromFolderSheet {
            id: imageFromFolderSheet
            anchors.fill: parent
            window: win
        }

        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list", "application/x-ambrosia-uri-list"]
            function dropFileUrls(ev) {
                const out = [];
                const raw = ev.urls;
                if (raw && raw.length > 0) {
                    for (let i = 0; i < raw.length; ++i) out.push(String(raw[i] || ""));
                }
                if (out.length === 0 && typeof ev.getDataAsString === "function") {
                    const rawList = String(ev.getDataAsString("text/uri-list") || ev.getDataAsString("application/x-ambrosia-uri-list") || "");
                    const lines = rawList.split(/\r?\n/);
                    for (let i = 0; i < lines.length; ++i) {
                        const s = lines[i].trim();
                        if (s !== "" && !s.startsWith("#")) out.push(s);
                    }
                }
                return out;
            }
            onEntered: function(drag) {
                const fmts = drag.formats || [];
                const hasUri = drag.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) { drag.accepted = false; return; }
                const urls = drag.urls || [];
                drag.accepted = urls.length === 0 || urls.some(u => {
                    const s = String(u || "").toLowerCase();
                    return s.startsWith("file://") && /\.(iso|img|raw|dmg)$/.test(s);
                });
            }
            onDropped: function(drop) {
                const fmts = drop.formats || [];
                const hasUri = drop.hasUrls || fmts.indexOf("text/uri-list") >= 0 || fmts.indexOf("application/x-ambrosia-uri-list") >= 0;
                if (!hasUri) return;
                let attachedAny = false;
                const urls = dropFileUrls(drop);
                for (let i = 0; i < urls.length; ++i) {
                    const u = urls[i];
                    const s = String(u || "").toLowerCase();
                    if (!s.startsWith("file://") || !/\.(iso|img|raw|dmg)$/.test(s))
                        continue;
                    Disks.attach(u);
                    attachedAny = true;
                }
                if (attachedAny)
                    drop.acceptProposedAction();
            }
        }

        // Resizing by the edges and corners.
        Repeater {
            model: win.maximized ? [] : [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.TopEdge, x: 8, y: 0, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.BottomEdge, x: 8, y: -5, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.TopEdge | Qt.LeftEdge, x: 0, y: 0, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
                { edges: Qt.TopEdge | Qt.RightEdge, x: -10, y: 0, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.LeftEdge, x: 0, y: -10, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.RightEdge, x: -10, y: -10, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
            ]
            Item {
                required property var modelData
                x: modelData.x < 0 ? frame.width + modelData.x : modelData.x
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: modelData.w < 0 ? frame.width + modelData.w : modelData.w
                height: modelData.h < 0 ? frame.height + modelData.h : modelData.h
                HoverHandler { cursorShape: parent.modelData.shape }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }
}
