import QtQuick
import Qt.labs.platform as Platform
import Preview

// A window's menus, exported to Ambrosia's menu bar over DBusMenu with
// their shortcuts (as Settings' MenuBar.qml). Ctrl is Command here; the
// window's own shortcuts take the keys, and PreviewWindow.act runs each
// once.
Platform.MenuBar {
    id: bar

    required property var preview
    readonly property var view: preview.view

    // The menu named for the app. Ambrosia's menu bar shows its rows in its
    // own menu of that name, over Hide and Quit (shell/AppMenu.qml), as a
    // Mac's app menu has them; elsewhere it is one more menu.
    Platform.Menu {
        // Ambrosia's menu bar holds this one open while anything of its own
        // is (the app menu, Window, the control center): the window stays lit.
        onAboutToShow: bar.preview.shellOpen = true
        onAboutToHide: bar.preview.shellOpen = false
        title: qsTr("Preview")
        Platform.MenuItem { text: qsTr("About Preview"); onTriggered: About.show("Preview", "org.ambrosia.preview") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Settings…"); shortcut: "Ctrl+,"; onTriggered: bar.preview.act("settings", () => Preferences.show("Preview", "SettingsWindow")) }
    }

    component Menu: Platform.Menu {
        onAboutToShow: bar.preview.menusOpen += 1
        onAboutToHide: bar.preview.menusOpen = Math.max(0, bar.preview.menusOpen - 1)
    }

    Menu {
        title: qsTr("File")
        Platform.MenuItem { text: qsTr("New from Clipboard"); shortcut: "Ctrl+N"; enabled: App.clipboardHasImage; onTriggered: bar.preview.act("newFromClipboard", App.newFromClipboard) }
        Platform.MenuItem { text: qsTr("Open…"); shortcut: "Ctrl+O"; onTriggered: bar.preview.act("open", () => App.chooseFiles()) }
        Menu {
            title: qsTr("Take Screenshot")
            Platform.MenuItem { text: qsTr("From Selection…"); onTriggered: App.takeScreenshot("region") }
            Platform.MenuItem { text: qsTr("From Window…"); onTriggered: App.takeScreenshot("window") }
            Platform.MenuItem { text: qsTr("From Entire Screen"); onTriggered: App.takeScreenshot("screen") }
        }
        // The documents last opened, newest first (the shell's menus draw
        // no icons, where a Mac's has each document's).
        Menu {
            id: recentMenu
            title: qsTr("Open Recent")
            Instantiator {
                model: App.recents
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    onTriggered: bar.preview.app.open([modelData.url])
                }
                onObjectAdded: (index, object) => recentMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => recentMenu.removeItem(object)
            }
            Platform.MenuSeparator { visible: App.recents.length > 0 }
            Platform.MenuItem { text: qsTr("Clear Menu"); enabled: App.recents.length > 0; onTriggered: App.clearRecents() }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close Window"); shortcut: "Ctrl+W"; onTriggered: bar.preview.act("close", bar.preview.close) }
        Platform.MenuItem { text: qsTr("Save"); shortcut: "Ctrl+S"; enabled: bar.preview.edited; onTriggered: bar.preview.act("save", bar.preview.save) }
        Platform.MenuItem { text: qsTr("Duplicate"); shortcut: "Ctrl+Shift+S"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("duplicate", bar.preview.duplicateDocument) }
        Platform.MenuItem { text: qsTr("Rename…"); enabled: bar.preview.showsDocument && !bar.preview.edited; onTriggered: bar.preview.act("rename", bar.preview.renameDocument) }
        Platform.MenuItem { text: qsTr("Move To…"); enabled: bar.preview.showsDocument && !bar.preview.edited; onTriggered: bar.preview.act("move", bar.preview.moveDocument) }
        Platform.MenuItem { text: qsTr("Move to Trash"); shortcut: "Ctrl+Backspace"; enabled: bar.preview.showsDocument && !bar.preview.edited; onTriggered: bar.preview.act("trash", bar.preview.trashDocument) }
        Platform.MenuItem { text: qsTr("Show in Files"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.revealDocument() }
        Platform.MenuItem { text: qsTr("Set Desktop Picture"); enabled: bar.preview.showsDocument && !bar.preview.pdf; onTriggered: bar.preview.setDesktopPicture() }
        Menu {
            title: qsTr("Share")
            enabled: bar.preview.showsDocument
            Platform.MenuItem { text: qsTr("Mail"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.shareDocument("mail") }
            Platform.MenuItem { text: qsTr("Messages"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.shareDocument("messages") }
            Platform.MenuItem { text: qsTr("Notes"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.shareDocument("notes") }
            Platform.MenuItem { text: qsTr("Add to Photos"); enabled: bar.preview.showsDocument && !bar.preview.pdf; onTriggered: bar.preview.shareDocument("photos") }
        }
        Platform.MenuItem { text: qsTr("Revert to Saved"); enabled: bar.preview.edited; onTriggered: bar.preview.revert() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Export…"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.exportAs(false) }
        Platform.MenuItem { text: qsTr("Export as PDF…"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.exportAs(true) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Print…"); shortcut: "Ctrl+P"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("print", bar.preview.printOut) }
    }
    Menu {
        id: editMenu
        title: qsTr("Edit")
        readonly property var field: {
            const f = bar.preview.activeFocusItem;
            return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
        }
        readonly property bool secret: !!(field && (field.echoMode === TextInput.Password || field.echoMode === TextInput.PasswordEchoOnEdit))
        Platform.MenuItem {
            text: editMenu.field === null && (bar.view?.undoLabel ?? "") !== "" ? qsTr("Undo %1").arg(bar.view.undoLabel) : qsTr("Undo")
            shortcut: "Ctrl+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canUndo) : (bar.view?.canUndo ?? false)
            onTriggered: editMenu.field !== null ? (editMenu.field.canUndo ? editMenu.field.undo() : undefined) : bar.preview.act("undo", () => bar.view.undo())
        }
        Platform.MenuItem {
            text: editMenu.field === null && (bar.view?.redoLabel ?? "") !== "" ? qsTr("Redo %1").arg(bar.view.redoLabel) : qsTr("Redo")
            shortcut: "Ctrl+Shift+Z"
            enabled: editMenu.field !== null ? Boolean(editMenu.field.canRedo) : (bar.view?.canRedo ?? false)
            onTriggered: editMenu.field !== null ? (editMenu.field.canRedo ? editMenu.field.redo() : undefined) : bar.preview.act("redo", () => bar.view.redo())
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Cut")
            shortcut: "Ctrl+X"
            enabled: editMenu.field !== null
                ? (!editMenu.secret && !editMenu.field.readOnly && String(editMenu.field.selectedText || "").length > 0)
                : (bar.preview.editable && (bar.view?.selected ?? false))
            onTriggered: {
                if (editMenu.field !== null) {
                    if (!editMenu.secret && !editMenu.field.readOnly) editMenu.field.cut();
                } else {
                    bar.preview.act("cut", () => bar.view.cut());
                }
            }
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            shortcut: "Ctrl+C"
            enabled: editMenu.field !== null
                ? (!editMenu.secret && String(editMenu.field.selectedText || "").length > 0)
                : (bar.view?.hasSelection ?? false)
            onTriggered: {
                if (editMenu.field !== null) {
                    if (!editMenu.secret) editMenu.field.copy();
                } else {
                    bar.preview.act("copy", bar.preview.copy);
                }
            }
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            shortcut: "Ctrl+V"
            enabled: editMenu.field !== null && !editMenu.field.readOnly && Boolean(editMenu.field.canPaste)
            onTriggered: { if (editMenu.field && !editMenu.field.readOnly) editMenu.field.paste(); }
        }
        Platform.MenuItem { text: qsTr("Delete"); enabled: bar.preview.editable && ((bar.view?.selected ?? false) || (bar.view?.chosen ?? -1) >= 0); onTriggered: bar.preview.act("delete", () => bar.view.deleteSelection()) }
        Platform.MenuItem {
            text: qsTr("Select All")
            shortcut: "Ctrl+A"
            enabled: editMenu.field !== null || (bar.view?.canSelectAll ?? false)
            onTriggered: editMenu.field !== null ? editMenu.field.selectAll() : bar.preview.act("selectAll", bar.preview.selectAll)
        }
        Platform.MenuItem { text: qsTr("Invert Selection"); shortcut: "Ctrl+Shift+I"; enabled: bar.preview.editable && (bar.view?.selected ?? false); onTriggered: bar.preview.act("invertSelection", () => bar.view.invertSelection()) }
        Platform.MenuSeparator {}
        Menu {
            title: qsTr("Speech")
            Platform.MenuItem {
                text: qsTr("Start Speaking")
                enabled: bar.preview.pdf && ((bar.view?.selectedText ?? "") !== "" || (bar.view?.allSelected ?? false))
                onTriggered: {
                    const text = (bar.view?.selectedText ?? "") !== "" ? bar.view.selectedText : (bar.view?.doc ? bar.view.doc.allText() : "");
                    if (text !== "") App.speak(text);
                }
            }
            Platform.MenuItem {
                text: qsTr("Stop Speaking")
                enabled: App.speaking
                onTriggered: App.stopSpeaking()
            }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Find…"); shortcut: "Ctrl+F"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("find", bar.preview.find) }
        Platform.MenuItem { text: qsTr("Find Next"); shortcut: "Ctrl+G"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("findNext", () => bar.preview.findNext(1)) }
        Platform.MenuItem { text: qsTr("Find Previous"); shortcut: "Ctrl+Shift+G"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("findPrevious", () => bar.preview.findNext(-1)) }
    }
    Menu {
        title: qsTr("View")
        Platform.MenuItem { text: qsTr("Hide Sidebar"); shortcut: "Ctrl+Alt+1"; checkable: true; checked: bar.preview.sidebarMode === "none"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("sidebarNone", () => bar.preview.sidebarMode = "none") }
        Platform.MenuItem { text: qsTr("Thumbnails"); shortcut: "Ctrl+Alt+2"; checkable: true; checked: bar.preview.sidebarMode === "thumbnails"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("sidebarThumbnails", () => bar.preview.sidebarMode = "thumbnails") }
        Platform.MenuItem { text: qsTr("Table of Contents"); shortcut: "Ctrl+Alt+3"; checkable: true; checked: bar.preview.sidebarMode === "outline"; enabled: bar.preview.hasOutline; onTriggered: bar.preview.act("sidebarOutline", () => bar.preview.sidebarMode = "outline") }
        Platform.MenuItem { text: qsTr("Highlights and Notes"); shortcut: "Ctrl+Alt+4"; checkable: true; checked: bar.preview.sidebarMode === "highlights"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("sidebarHighlights", () => bar.preview.sidebarMode = "highlights") }
        Platform.MenuItem { text: qsTr("Bookmarks"); shortcut: "Ctrl+Alt+5"; checkable: true; checked: bar.preview.sidebarMode === "bookmarks"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("sidebarBookmarks", () => bar.preview.sidebarMode = "bookmarks") }
        Platform.MenuItem { text: qsTr("Contact Sheet"); shortcut: "Ctrl+Alt+6"; checkable: true; checked: bar.preview.contactSheet; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("contactSheet", bar.preview.toggleContactSheet) }
        Platform.MenuSeparator {}
        // How a PDF's pages are laid: every page down the view, or one
        // or two at a time.
        Platform.MenuItem { text: qsTr("Continuous Scroll"); shortcut: "Ctrl+1"; checkable: true; checked: bar.preview.pdf && (bar.view?.mode ?? "") === "continuous"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("continuous", () => bar.view.setMode("continuous")) }
        Platform.MenuItem { text: qsTr("Single Page"); shortcut: "Ctrl+2"; checkable: true; checked: bar.preview.pdf && (bar.view?.mode ?? "") === "single"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("single", () => bar.view.setMode("single")) }
        Platform.MenuItem { text: qsTr("Two Pages"); shortcut: "Ctrl+3"; checkable: true; checked: bar.preview.pdf && (bar.view?.mode ?? "") === "two"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("two", () => bar.view.setMode("two")) }
        Platform.MenuItem { text: qsTr("Two Pages Cover Page"); checkable: true; checked: bar.preview.pdf && (bar.view?.bookCover ?? false); enabled: bar.preview.canFind && (bar.view?.mode ?? "") === "two"; onTriggered: bar.view.toggleBookCover() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.preview.markupUp ? qsTr("Hide Markup Toolbar") : qsTr("Show Markup Toolbar"); shortcut: "Ctrl+Shift+A"; enabled: bar.preview.canMarkup || bar.preview.markupShown; onTriggered: bar.preview.act("markup", bar.preview.toggleMarkup) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Actual Size"); shortcut: "Ctrl+0"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("actualSize", () => bar.view.actualSize()) }
        Platform.MenuItem { text: qsTr("Zoom to Fit"); shortcut: "Ctrl+9"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("zoomToFit", () => bar.view.zoomToFit()) }
        Platform.MenuItem { text: qsTr("Zoom In"); shortcut: "Ctrl++"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("zoomIn", () => bar.view.zoomIn()) }
        Platform.MenuItem { text: qsTr("Zoom Out"); shortcut: "Ctrl+-"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("zoomOut", () => bar.view.zoomOut()) }
        Platform.MenuItem { text: qsTr("Scale…"); enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("scale", bar.preview.askScale) }
        Platform.MenuSeparator {}
        // Full-screen Slideshow (⇧⌘F) and Enter/Exit Full Screen (⌃⌘F).
        Platform.MenuItem { text: bar.preview.slideshowActive ? qsTr("Exit Slideshow") : qsTr("Slideshow"); shortcut: "Ctrl+Shift+F"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("slideshow", bar.preview.toggleSlideshow) }
        Platform.MenuItem { text: bar.preview.visibility === Window.FullScreen ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"); shortcut: "Meta+Ctrl+F"; onTriggered: bar.preview.visibility === Window.FullScreen ? bar.preview.showNormal() : bar.preview.showFullScreen() }
    }
    Menu {
        title: qsTr("Go")
        Platform.MenuItem { text: qsTr("Previous Item"); shortcut: "Alt+Up"; enabled: (bar.view?.currentPage ?? 0) > 0; onTriggered: bar.preview.act("previous", () => bar.view.goToPage(bar.view.currentPage - 1)) }
        Platform.MenuItem { text: qsTr("Next Item"); shortcut: "Alt+Down"; enabled: (bar.view?.currentPage ?? 0) < (bar.view?.pageCount ?? 0) - 1; onTriggered: bar.preview.act("next", () => bar.view.goToPage(bar.view.currentPage + 1)) }
        Platform.MenuItem { text: qsTr("First Page"); shortcut: "Ctrl+Alt+Up"; enabled: (bar.view?.currentPage ?? 0) > 0; onTriggered: bar.preview.act("firstPage", () => bar.view.goToPage(0)) }
        Platform.MenuItem { text: qsTr("Last Page"); shortcut: "Ctrl+Alt+Down"; enabled: (bar.view?.currentPage ?? 0) < (bar.view?.pageCount ?? 0) - 1; onTriggered: bar.preview.act("lastPage", () => bar.view.goToPage(bar.view.pageCount - 1)) }
        Platform.MenuItem { text: qsTr("Go to Page…"); shortcut: "Ctrl+Alt+G"; enabled: bar.preview.showsDocument && (bar.view?.pageCount ?? 0) > 1; onTriggered: bar.preview.act("goTo", bar.preview.goTo) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Back"); shortcut: "Ctrl+["; enabled: bar.view?.canGoBack ?? false; onTriggered: bar.preview.act("back", () => bar.view.back()) }
        Platform.MenuItem { text: qsTr("Forward"); shortcut: "Ctrl+]"; enabled: bar.view?.canGoForward ?? false; onTriggered: bar.preview.act("forward", () => bar.view.forward()) }
    }
    Menu {
        title: qsTr("Tools")
        Platform.MenuItem { text: qsTr("Rectangular Selection"); checkable: true; checked: bar.preview.editable && (bar.view?.tool ?? "") === ""; enabled: bar.preview.editable; onTriggered: bar.view.tool = "" }
        Platform.MenuItem { text: qsTr("Elliptical Selection"); checkable: true; checked: bar.preview.editable && (bar.view?.tool ?? "") === "ellipse"; enabled: bar.preview.editable; onTriggered: bar.view.tool = "ellipse" }
        Platform.MenuItem { text: qsTr("Lasso Selection"); checkable: true; checked: bar.preview.editable && (bar.view?.tool ?? "") === "lasso"; enabled: bar.preview.editable; onTriggered: bar.view.tool = "lasso" }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: bar.preview.inspecting ? qsTr("Hide Inspector") : qsTr("Show Inspector"); shortcut: "Ctrl+I"; enabled: bar.preview.showsDocument || bar.preview.inspecting; onTriggered: bar.preview.act("inspect", bar.preview.inspect) }
        Platform.MenuItem { text: bar.preview.magnifierOn ? qsTr("Hide Magnifier") : qsTr("Show Magnifier"); shortcut: bar.preview.textInputFocused ? "" : "`"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("magnifier", bar.preview.toggleMagnifier) }
        Platform.MenuItem { text: bar.preview.currentPageBookmarked ? qsTr("Remove Bookmark") : qsTr("Add Bookmark"); shortcut: "Ctrl+D"; enabled: bar.preview.canFind; onTriggered: bar.preview.act("bookmark", bar.preview.toggleBookmark) }
        Platform.MenuItem { text: qsTr("Highlight Text"); shortcut: "Meta+Ctrl+H"; enabled: bar.preview.pdf && (bar.view?.selectedText ?? "") !== ""; onTriggered: bar.view.highlightSelection("yellow") }
        Platform.MenuItem { text: qsTr("Underline Text"); enabled: bar.preview.pdf && (bar.view?.selectedText ?? "") !== ""; onTriggered: bar.view.highlightSelection("underline") }
        Platform.MenuItem { text: qsTr("Strikethrough Text"); enabled: bar.preview.pdf && (bar.view?.selectedText ?? "") !== ""; onTriggered: bar.view.highlightSelection("strike") }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Adjust Color…"); shortcut: "Ctrl+Alt+C"; enabled: bar.preview.editable; onTriggered: bar.preview.act("adjustColor", bar.preview.adjustColor) }
        Platform.MenuItem { text: qsTr("Adjust Size…"); enabled: bar.preview.editable; onTriggered: bar.preview.adjustSize() }
        Platform.MenuItem { text: qsTr("Assign Profile…"); enabled: bar.preview.editable; onTriggered: bar.preview.assignProfile() }
        Platform.MenuSeparator {}
        // A shape or words put on the picture (the Markup toolbar's own
        // shapes, by name). No keys: a Mac's ⌃⌘R and ⌃⌘A are the desktop's
        // here (Spectacle's Record Window, KWin's window wanting attention).
        Menu {
            title: qsTr("Annotate")
            Platform.MenuItem { text: qsTr("Rectangle"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("rect") }
            Platform.MenuItem { text: qsTr("Oval"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("oval") }
            Platform.MenuItem { text: qsTr("Star"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("star") }
            Platform.MenuItem { text: qsTr("Polygon"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("polygon") }
            Platform.MenuItem { text: qsTr("Speech Bubble"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("bubble") }
            Platform.MenuItem { text: qsTr("Highlight Mask"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("mask") }
            Platform.MenuItem { text: qsTr("Loupe"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("loupe") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Line"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("line") }
            Platform.MenuItem { text: qsTr("Arrow"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("arrow") }
            Platform.MenuItem { text: qsTr("Text"); enabled: bar.preview.canMarkup; onTriggered: bar.preview.annotate("text") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Rotate Left"); shortcut: "Ctrl+L"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("rotateLeft", () => bar.view.rotate(-1)) }
        Platform.MenuItem { text: qsTr("Rotate Right"); shortcut: "Ctrl+R"; enabled: bar.preview.showsDocument; onTriggered: bar.preview.act("rotateRight", () => bar.view.rotate(1)) }
        Platform.MenuItem { text: qsTr("Flip Horizontal"); enabled: bar.preview.editable; onTriggered: bar.view.flip(true) }
        Platform.MenuItem { text: qsTr("Flip Vertical"); enabled: bar.preview.editable; onTriggered: bar.view.flip(false) }
        Platform.MenuItem { text: qsTr("Crop"); shortcut: "Ctrl+K"; enabled: bar.preview.editable && (bar.view?.selected ?? false); onTriggered: bar.preview.act("crop", () => bar.view.crop()) }
        Platform.MenuItem { text: qsTr("Copy Subject"); enabled: bar.preview.editable; onTriggered: bar.preview.act("copySubject", () => bar.view.copySubject()) }
        Platform.MenuItem { text: qsTr("Copy Live Text"); enabled: bar.preview.editable; onTriggered: bar.preview.act("copyLiveText", () => bar.view.copyLiveText()) }
        Platform.MenuItem { text: qsTr("Remove Background"); shortcut: "Ctrl+Shift+K"; enabled: bar.preview.editable; onTriggered: bar.preview.act("removeBackground", () => bar.view.removeBackground()) }
    }
    Menu {
        title: qsTr("Window")
        Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: bar.preview.act("minimize", bar.preview.showMinimized) }
        Platform.MenuItem { text: qsTr("Zoom"); onTriggered: bar.preview.toggleZoom() }
    }
}
