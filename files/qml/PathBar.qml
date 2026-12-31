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
        const safeDecode = (s) => { try { return decodeURIComponent(s); } catch (e) { return s; } };
        const encodeFileUrl = (p) => "file://" + p.split("/").map(encodeURIComponent).join("/");
        const urlStr = url.toString();
        const suffix = urlStr.startsWith(from) ? urlStr.slice(from.length) : urlStr.slice(7);
        const parts = safeDecode(suffix).split("/").filter(p => p.length > 0);
        const list = [volume.url !== undefined ? { name: volume.name, url: from, root: true, glyph: volume.glyph }
                                               : { name: Places.computer, url: "file:///", root: true, glyph: "drive" }];
        let path = safeDecode(from.slice(7));
        for (const part of parts) {
            path += "/" + part;
            list.push({ name: part, url: encodeFileUrl(path) });
        }
        // A search's item itself: opened, not gone into.
        if (finder.searching && !finder.model.isDirAt(finder.shownRow))
            list[list.length - 1].item = true;
        return list;
    }

    Rectangle {
        width: parent.width
        height: 1
        color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.20))
            : Finder.pathBarRule
    }

    Row {
        id: crumbRow
        anchors.left: parent.left
        anchors.leftMargin: 13.5
        height: parent.height
        spacing: 4.5
        Repeater {
            model: bar.crumbs
            Row {
                id: crumb
                required property var modelData
                required property int index
                height: bar.height
                spacing: 4.5
                Item {
                    visible: crumb.index > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 11
                    Glyph {
                        anchors.centerIn: parent
                        name: "pathSeparator"
                        size: 10
                        color: Finder.pathBarInk
                        transform: Scale { origin.x: 5; xScale: bar.LayoutMirroring.enabled ? -1 : 1 }
                    }
                }
                // Compact vertical silver drive icon for root volume (matching macOS 26 Path Bar).
                Rectangle {
                    visible: crumb.modelData.root === true && (crumb.modelData.glyph ?? "drive") === "drive"
                    anchors.verticalCenter: parent.verticalCenter
                    width: 11
                    height: 13
                    radius: 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Finder.dark ? "#d8d8d8" : "#d4d4d4" }
                        GradientStop { position: 0.78; color: Finder.dark ? "#a4a4a4" : "#a8a8a8" }
                        GradientStop { position: 1.0; color: Finder.dark ? "#7a7a7a" : "#808080" }
                    }
                    border.width: 0.5
                    border.color: Finder.dark ? "#666666" : "#8c8c8c"
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 1.5
                        width: parent.width - 3
                        height: 1
                        radius: 0.5
                        color: Finder.dark ? "#545454" : "#666666"
                    }
                }
                Glyph {
                    visible: crumb.modelData.root === true && (crumb.modelData.glyph ?? "drive") !== "drive"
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
                    font.letterSpacing: 0.06
                    font.weight: Font.Medium
                    font.underline: crumbHover.hovered
                    color: drop.containsDrag ? Theme.accent.bg : Finder.pathBarInk
                    Accessible.role: Accessible.Button
                    Accessible.name: crumb.modelData.name
                    HoverHandler {
                        id: crumbHover
                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        id: crumbTap
                        onTapped: {
                            if (crumb.modelData.item === true)
                                bar.finder.openSelection();
                            else if (!bar.finder.isPanel && (crumbTap.point.modifiers & (Qt.ControlModifier | Qt.MetaModifier)))
                                bar.finder.openFolderBeside(Qt.url(crumb.modelData.url));
                            else
                                bar.finder.go(crumb.modelData.url);
                        }
                    }
                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: (point) => bar.finder.pathCrumbMenu(crumb.modelData, point.scenePosition.x, point.scenePosition.y)
                    }
                    // Each folder takes drops, as Finder's path bar does.
                    DropArea {
                        id: drop
                        anchors.fill: parent
                        anchors.margins: -4
                        enabled: crumb.modelData.item !== true && crumb.modelData.url.toString().startsWith("file:///") && crumb.modelData.url.toString() !== "file:///"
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
