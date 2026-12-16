import QtQuick
import Ambrosia
import Files

// The path bar along the window's bottom: each folder from the computer down
// to this one, separated by chevrons; a click goes there.
Rectangle {
    id: bar

    required property var finder

    height: Finder.pathBar
    color: Finder.pathBarFill

    // [{name, url}] from the root down: to this folder, or in a search to
    // the item selected, as Finder's search shows where it is.
    readonly property var crumbs: {
        const url = finder.searching ? (finder.shownRow >= 0 ? finder.model.urlAt(finder.shownRow) : "") : finder.url;
        if (url.toString() === "")
            return [];
        if (url.toString().indexOf("file://") !== 0)
            return [{ name: finder.title, url: url }];
        // On another disk the path starts at the disk, as Finder's does
        // (read again whenever the sidebar's disks change).
        const volume = Places.sections.length > 0 ? Places.volumeOf(url) : ({});
        const from = volume.url !== undefined ? volume.url.toString().replace(/\/+$/, "") : "file://";
        const parts = decodeURIComponent(url.toString().slice(from.length)).split("/").filter(p => p.length > 0);
        const list = [volume.url !== undefined ? { name: volume.name, url: from, root: true, glyph: volume.glyph }
                                               : { name: Places.computer, url: "file:///", root: true, glyph: "drive" }];
        let path = decodeURIComponent(from.slice(7));
        for (const part of parts) {
            path += "/" + part;
            list.push({ name: part, url: "file://" + path });
        }
        // A search's item itself: opened, not gone into.
        if (finder.searching && !finder.model.isDirAt(finder.shownRow))
            list[list.length - 1].item = true;
        return list;
    }

    Rectangle {
        width: parent.width
        height: 0.5
        color: Finder.pathBarRule
    }

    Row {
        x: 14
        height: parent.height
        spacing: 4
        Repeater {
            model: bar.crumbs
            Row {
                id: crumb
                required property var modelData
                required property int index
                height: bar.height
                spacing: 4
                Glyph {
                    visible: crumb.index > 0
                    anchors.verticalCenter: parent.verticalCenter
                    name: "pathSeparator"
                    size: 11
                    color: Finder.pathBarInk
                }
                Glyph {
                    visible: crumb.modelData.root === true
                    anchors.verticalCenter: parent.verticalCenter
                    name: crumb.modelData.glyph ?? "drive"
                    size: 13
                    color: Finder.pathBarInk
                }
                FileIcon {
                    visible: crumb.modelData.root !== true
                    anchors.verticalCenter: parent.verticalCenter
                    size: 14
                    kind: crumb.modelData.item === true ? "document" : "folder"
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: crumb.modelData.name
                    style: Theme.text.callout
                    font.pixelSize: 11
                    font.letterSpacing: 0
                    font.weight: Font.Normal
                    color: drop.containsDrag ? Theme.accent.bg : Finder.pathBarInk
                    TapHandler { onTapped: crumb.modelData.item === true ? bar.finder.openSelection() : bar.finder.go(crumb.modelData.url) }
                    // Each folder takes drops, as Finder's path bar does.
                    DropArea {
                        id: drop
                        anchors.fill: parent
                        anchors.margins: -4
                        enabled: crumb.modelData.url.toString().startsWith("file:///") && crumb.modelData.url.toString() !== "file:///"
                        keys: ["text/uri-list"]
                        onEntered: (drag) => {
                            drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
                            bar.finder.springOver(crumb.modelData.url);
                        }
                        onExited: bar.finder.springLeft()
                        onDropped: (drop) => drop.accept(bar.finder.dropOn(drop.urls, Qt.url(crumb.modelData.url), drop.supportedActions))
                    }
                }
            }
        }
    }
}
