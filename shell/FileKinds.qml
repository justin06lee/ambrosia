pragma Singleton
import Quickshell
import QtQuick

// The icon a file wears where the shell shows files (a Dock stack, the
// desktop), from its kind as `file --mime-type` names it — with extension
// fallback so empty/new files (inode/x-empty) and generic streams still wear
// Ambrosia's crisp document/PDF/archive/spreadsheet icons instead of missing
// icon checkerboards.
Singleton {
    // Pictures Qt can draw are their own icons.
    readonly property var pictures: /^image\/(png|jpeg|gif|webp|bmp|svg\+xml)$/

    readonly property var extIcons: ({
        pdf: "application-pdf",
        txt: "text-plain", md: "text-markdown", rtf: "application-rtf",
        doc: "application-msword", docx: "application-msword", odt: "application-vnd.oasis.opendocument.text",
        csv: "text-csv", xls: "application-vnd.ms-excel", xlsx: "application-vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ods: "application-vnd.oasis.opendocument.spreadsheet",
        ppt: "application-vnd.ms-powerpoint", pptx: "application-vnd.openxmlformats-officedocument.presentationml.presentation",
        odp: "application-vnd.oasis.opendocument.presentation",
        zip: "application-zip", tar: "application-x-tar", gz: "application-gzip", tgz: "application-x-compressed-tar",
        bz2: "application-x-bzip2", xz: "application-x-xz", zst: "application-zstd", "7z": "application-x-7z-compressed", rar: "application-x-rar",
        js: "text-javascript", ts: "text-javascript", mjs: "text-javascript", json: "application-json",
        py: "text-x-python", sh: "text-x-shellscript", c: "text-x-csrc", cpp: "text-x-c++src", h: "text-x-chdr",
        rs: "text-x-rust", go: "text-x-go", qml: "text-x-qml", html: "text-html", css: "text-css", xml: "text-xml", yaml: "application-x-yaml", toml: "application-toml",
        mp3: "audio-mpeg", wav: "audio-x-wav", flac: "audio-flac", m4a: "audio-mp4", ogg: "audio-ogg",
        mp4: "video-mp4", mov: "video-quicktime", mkv: "video-x-matroska", webm: "video-webm", avi: "video-x-msvideo",
        png: "image-png", jpg: "image-jpeg", jpeg: "image-jpeg", gif: "image-gif", webp: "image-webp", svg: "image-svg+xml",
        dmg: "application-x-apple-diskimage", iso: "application-x-cd-image", img: "application-x-raw-disk-image",
        appimage: "application-vnd.appimage",
        ttf: "font-ttf", otf: "font-otf", woff: "font-woff", woff2: "font-woff2",
        ics: "text-calendar", eml: "message-rfc822", mbox: "application-mbox",
        vcf: "text-vcard",
        pem: "application-x-pem-file", crt: "application-x-x509-ca-cert", cer: "application-pkix-cert", p12: "application-x-pkcs12",
        m3u: "audio-x-mpegurl", m3u8: "application-vnd.apple.mpegurl", pls: "audio-x-scpls",
        sqlite: "application-vnd.sqlite3", sqlite3: "application-vnd.sqlite3", db: "application-x-sqlite3",
    })

    function url(path) {
        if (!path) return "";
        return "file://" + String(path).split("/").map(encodeURIComponent).join("/");
    }
    function extIcon(path) {
        if (!path) return "";
        const base = path.split("/").pop() || "";
        const dot = base.lastIndexOf(".");
        if (dot <= 0) return "";
        const ext = base.slice(dot + 1).toLowerCase();
        return Object.prototype.hasOwnProperty.call(extIcons, ext) ? extIcons[ext] : "";
    }
    // By the icon theme's names: text/plain is text-plain, falling back safely
    // to Ambrosia's document page (text-plain) so unknown/empty files never hit
    // missing-icon checkerboards.
    function icon(kind, path) {
        if (kind === "inode/directory") return Quickshell.iconPath("folder", "inode-directory");
        const byExt = extIcon(path);
        if (byExt && (kind === "inode/x-empty" || kind === "application/octet-stream" || kind === "text/plain" || !kind))
            return Quickshell.iconPath(byExt, "text-plain");
        if (!kind || kind === "inode/x-empty" || kind === "application/octet-stream")
            return Quickshell.iconPath("text-plain", "text-x-generic");
        const mime = kind.replace("/", "-");
        return Quickshell.iconPath(mime, byExt || "text-plain");
    }
    function isPicture(kind) {
        return pictures.test(kind);
    }
    function iconFor(kind, path) {
        return isPicture(kind) ? url(path) : icon(kind, path);
    }
    function setDesktopPicture(path) {
        if (!path) return;
        Settings.wallpaper = path;
        const rec = Array.from(Settings.wallpaperRecent ?? []);
        if (!rec.includes(path))
            Settings.wallpaperRecent = [path].concat(rec).slice(0, 12);
    }
    function openWithEntries(path, mime) {
        if (!path) return [];
        const m = String(mime || "");
        const lower = String(path).toLowerCase();
        const isImg = m.startsWith("image/");
        const isPdf = m === "application/pdf";
        const isDir = m === "inode/directory";
        const isIcs = m === "text/calendar" || lower.endsWith(".ics");
        const isMail = m === "message/rfc822" || lower.endsWith(".eml");
        const isAudio = m.startsWith("audio/") || /\.(mp3|m4a|flac|wav|ogg|aac|m3u8?|pls)$/.test(lower);
        const isFont = m.startsWith("font/") || /\.(ttf|otf|woff2?)$/.test(lower);
        const rows = [];
        if (isDir) {
            rows.push({ text: Tr.t("Files"), action: () => Session.open(path) });
            rows.push({ text: Tr.t("Terminal"), action: () => Session.openTerminal(path) });
        } else {
            if (isImg || isPdf)
                rows.push({ text: Tr.t("Preview"), action: () => Session.run(["ambrosia-preview", "--", path]) });
            if (isImg)
                rows.push({ text: Tr.t("Photos"), action: () => Session.run(["ambrosia-photos", "--", path]) });
            if (isIcs) {
                rows.push({ text: Tr.t("Calendar"), action: () => Session.run(["ambrosia-calendar", "--", path]) });
                rows.push({ text: Tr.t("Reminders"), action: () => Session.run(["ambrosia-reminders", "--", path]) });
            }
            if (isMail)
                rows.push({ text: Tr.t("Mail"), action: () => Session.run(["ambrosia-mail", "--", path]) });
            if (isAudio)
                rows.push({ text: Tr.t("Music"), action: () => Session.run(["ambrosia-music", "--", path]) });
            if (isFont)
                rows.push({ text: Tr.t("Font Book"), action: () => Session.run(["ambrosia-fontbook", "--", path]) });
            rows.push({ text: Tr.t("TextEdit"), action: () => Session.run(["ambrosia-textedit", "--", path]) });
            if (!isImg && !isPdf)
                rows.push({ text: Tr.t("Preview"), action: () => Session.run(["ambrosia-preview", "--", path]) });
        }
        return rows;
    }
    function shareEntries(path, mime, copyAction) {
        const target = Array.isArray(path) ? String(path[0] || "") : String(path || "");
        if (!target) return [];
        const base = target.slice(target.lastIndexOf("/") + 1);
        const isImg = String(mime || "").startsWith("image/") || /\.(png|jpe?g|webp|gif|bmp|heic|heif|tiff?)$/i.test(target);
        const onCopy = typeof copyAction === "function" ? copyAction : (() => Session.copyText(target));
        return [
            { text: Tr.t("Mail"), action: () => Session.run(["ambrosia-mail", "--attach", target, "--", "mailto:?subject=" + encodeURIComponent(base)]) },
            { text: Tr.t("Messages"), action: () => {
                if (isImg)
                    Quickshell.execDetached(["sh", "-c", '[ -f "$1" ] && { m=$(file --brief --mime-type -- "$1" 2>/dev/null); case "$m" in image/*) ;; *) m="image/png" ;; esac; wl-copy --type "$m" < "$1" 2>/dev/null || true; }; ambrosia-messages --new >/dev/null 2>&1 &', "sh", target]);
                else {
                    Session.copyText(target);
                    Session.run(["ambrosia-messages", "--new"]);
                }
            } },
            { text: Tr.t("Notes"), action: () => Session.run(["ambrosia-notes", "--", target]) },
            { separator: true },
            { text: Tr.t("Copy Pathname"), action: onCopy },
        ];
    }
    function runFilesQuickAction(action, paths) {
        const list = (Array.isArray(paths) ? paths : [paths]).map(p => String(p || "")).filter(Boolean);
        if (list.length === 0) return;
        const cmd = [
            "busctl", "--user", "call",
            "org.ambrosia.files", "/org/ambrosia/files",
            "org.ambrosia.Files", "QuickAction",
            "sas", action, String(list.length)
        ].concat(list.map(p => url(p)));
        Quickshell.execDetached(cmd);
    }
    function quickActionEntries(paths, mime, afterAction) {
        const list = (Array.isArray(paths) ? paths : [paths]).map(p => String(p || "")).filter(Boolean);
        if (list.length === 0) return [];
        const imgRe = /\.(jpe?g|png|tiff?|bmp|webp)$/i;
        const allImages = list.every((p, idx) => imgRe.test(p) || (idx === 0 && list.length === 1 && String(mime || "").startsWith("image/")));
        const one = list.length === 1 ? list[0] : "";
        const isPdf = one !== "" && (String(mime || "") === "application/pdf" || /\.pdf$/i.test(one));
        const isDir = one !== "" && String(mime || "") === "inode/directory";
        const done = () => { if (typeof afterAction === "function") afterAction(); };
        const rows = [];
        if (allImages) {
            rows.push({ text: Tr.t("Rotate Left"), action: () => { runFilesQuickAction("rotateLeft", list); done(); } });
            if (one !== "")
                rows.push({ text: Tr.t("Markup"), action: () => { Session.run(["ambrosia-preview", "--markup", "--", one]); done(); } });
            rows.push({ text: Tr.t("Create PDF"), action: () => { runFilesQuickAction("createPdf", list); done(); } });
            rows.push({ text: Tr.t("Remove Background"), action: () => { runFilesQuickAction("removeBackground", list); done(); } });
            if (one !== "") {
                rows.push({ text: Tr.t("Copy Subject"), action: () => { runFilesQuickAction("copySubject", [one]); done(); } });
                rows.push({ text: Tr.t("Copy Live Text"), action: () => { runFilesQuickAction("copyLiveText", [one]); done(); } });
            }
            rows.push({ separator: true });
            rows.push({ text: Tr.t("Convert to PNG"), action: () => { runFilesQuickAction("convertPng", list); done(); } });
            rows.push({ text: Tr.t("Convert to JPEG"), action: () => { runFilesQuickAction("convertJpeg", list); done(); } });
            if (one !== "") {
                rows.push({ separator: true });
                rows.push({ text: Tr.t("Set Desktop Picture"), action: () => { setDesktopPicture(one); done(); } });
            }
        } else if (isPdf) {
            rows.push({ text: Tr.t("Markup"), action: () => { Session.run(["ambrosia-preview", "--markup", "--", one]); done(); } });
        } else if (isDir) {
            rows.push({ text: Tr.t("Open in Terminal"), action: () => { Session.openTerminal(one); done(); } });
            const cleanDir = one.replace(/\/+$/, "");
            const pinned = Array.from(Settings.dockFolders ?? []).includes(cleanDir);
            rows.push({
                text: pinned ? Tr.t("Remove from Dock") : Tr.t("Add to Dock"),
                action: () => {
                    if (!cleanDir) return;
                    const cur = Array.from(Settings.dockFolders ?? []);
                    if (cur.includes(cleanDir))
                        Settings.dockFolders = cur.filter(p => p !== cleanDir);
                    else if (cur.length < 32)
                        Settings.dockFolders = cur.concat([cleanDir]);
                    done();
                }
            });
        }
        return rows;
    }
}
