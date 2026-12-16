import QtQuick
import QtQuick.Window
import Ambrosia
import Photos
import "photos.mjs" as Logic

// Info (Window ▸ Info, ⌘I): a small panel that says what the chosen
// picture is, as a Mac's does: a title that can be given it, its file's
// name, when it was taken; in a well what took it and how (the camera
// and lens, its size in pixels and on disk, and the exposure: only what
// its file says); and the folder it lies in. With several chosen, or
// none, it says so. The layout is ours in a Mac's manner (its own was
// not measured).
Window {
    id: panel

    // The PhotosWindow it is about.
    required property var window
    readonly property var paths: { window.pickRevision; window.showing; return visible ? window.targets() : []; }
    readonly property var about: { Library.revision; return paths.length === 1 ? Library.info(paths[0]) : ({}); }
    readonly property bool one: about.name !== undefined
    readonly property var exposure: [about.iso, about.focal, about.ev, about.aperture, about.shutter].filter(each => each !== undefined)
    readonly property bool looksActive: active || App.active
    readonly property int bar: 28
    readonly property int tall: bar + (one ? column.height + 28 : 96)

    // As tall as what it says, and no other size (as Preview's inspector).
    function fit() {
        minimumHeight = Math.min(minimumHeight, tall);
        maximumHeight = Math.max(maximumHeight, tall);
        height = tall;
        minimumHeight = tall;
        maximumHeight = tall;
    }
    onTallChanged: fit()
    onHeightChanged: if (height !== tall) Qt.callLater(fit)
    Component.onCompleted: fit()
    // KWin keeps its place under this name (../kit/placing.h).
    property string frameName: "info"

    width: 300
    height: 200
    minimumWidth: 300
    maximumWidth: 300
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: "Info"

    // The window's menus stay in the bar while the panel has the keys.
    MenuBar { photos: panel.window }
    onVisibleChanged: if (visible) App.decorate(panel, 16)

    // (⌘W and ⌘I come by the window's menus, which close what is in front.)
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: panel.window.act("info", panel.close) }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: panel.window.act("close", panel.close) }

    component Words: Text {
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: Look.second
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Look.cardFill
        border.width: 1
        border.color: Look.infoRim

        // The bar: the panel moves by it. Close alone is lit; a panel
        // neither minimizes nor zooms.
        Item {
            width: parent.width
            height: panel.bar
            DragHandler {
                target: null
                onActiveChanged: if (active) panel.startSystemMove()
            }
            Row {
                x: 10
                y: (panel.bar - 12) / 2
                spacing: 8
                HoverHandler { id: overLights }
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        readonly property bool lit: index === 0 && (panel.looksActive || overLights.hovered)
                        width: 12
                        height: width
                        radius: width / 2
                        color: lit ? Theme.windowControls.close : (Look.dark ? "#555551" : "#d9d9d9")
                        border.width: 0.5
                        border.color: lit ? Theme.windowControls.closeRim : Qt.rgba(0, 0, 0, Theme.dark ? 0.25 : 0.12)
                        TapHandler { enabled: parent.index === 0; onTapped: panel.close() }
                    }
                }
            }
            Label {
                anchors.centerIn: parent
                text: "Info"
                font.weight: 700
                color: panel.looksActive ? Look.title : Look.textInactive
            }
            Rectangle {
                y: parent.height - 0.5
                width: parent.width
                height: 0.5
                color: Look.dark ? "#383635" : "#e5e5e5"
            }
        }

        // Several chosen, or none.
        Label {
            visible: !panel.one
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.bar + 24
            text: panel.paths.length > 1 ? Logic.countText(panel.paths.length) + " Selected" : "No Photo Selected"
            font.pixelSize: 15
            font.weight: 600
            color: Look.second
        }

        Column {
            id: column
            visible: panel.one
            x: 16
            y: panel.bar + 10
            width: parent.width - 32
            spacing: 2

            // The title: typed here, kept by the library.
            Item {
                width: parent.width
                height: 24
                TextInput {
                    id: title
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 15
                    font.weight: 700
                    color: Look.title
                    selectionColor: Look.selection
                    selectedTextColor: Look.title
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Title"
                    // What the field was filled with: only words typed
                    // since are kept.
                    property string was: ""
                    property string whose: ""
                    function fill() {
                        whose = panel.about.path ?? "";
                        was = panel.about.title ?? "";
                        text = was;
                    }
                    function keep() {
                        if (whose !== "" && text.trim() !== was) {
                            was = text.trim();
                            Library.setTitle(whose, text);
                        }
                    }
                    Connections {
                        target: panel
                        function onAboutChanged() {
                            if (title.whose !== (panel.about.path ?? ""))
                                title.keep();
                            if (!title.activeFocus || title.whose !== (panel.about.path ?? ""))
                                title.fill();
                        }
                    }
                    Component.onCompleted: fill()
                    onEditingFinished: keep()
                    Keys.onEscapePressed: { text = was; focus = false; }
                    Text {
                        visible: title.text === "" && !title.activeFocus
                        text: "Add a Title"
                        font: title.font
                        color: Look.faint
                        renderType: Text.NativeRendering
                    }
                }
            }
            Words {
                width: parent.width
                elide: Text.ElideMiddle
                text: panel.about.name ?? ""
            }
            Words {
                width: parent.width
                elide: Text.ElideRight
                visible: panel.about.taken !== undefined
                text: panel.about.taken !== undefined ? Logic.dayTitle(panel.about.taken) + "  " + Logic.timeText(panel.about.taken, App.hour24) : ""
            }
            Item { width: 1; height: 8 }

            // What took it, and how.
            Rectangle {
                width: parent.width
                height: well.height
                radius: 10
                color: Look.well
                border.width: 1
                border.color: Look.wellLine
                Column {
                    id: well
                    width: parent.width
                    Item {
                        width: parent.width
                        height: 30
                        Label {
                            x: 10
                            width: parent.width - 20 - kind.width - 8
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: panel.about.camera ?? "No camera information"
                            font.weight: 600
                            color: panel.about.camera !== undefined ? Look.text : Look.second
                        }
                        // The file's kind, on a small plate.
                        Rectangle {
                            id: kind
                            x: parent.width - width - 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: kindWords.implicitWidth + 10
                            height: 16
                            radius: 4
                            color: Look.wellLine
                            Words {
                                id: kindWords
                                anchors.centerIn: parent
                                text: panel.about.kind ?? ""
                                font.pixelSize: 10
                                font.weight: 600
                                color: Look.text
                            }
                        }
                    }
                    Words {
                        x: 10
                        width: parent.width - 20
                        height: visible ? 18 : 0
                        visible: panel.about.lens !== undefined
                        elide: Text.ElideRight
                        text: panel.about.lens ?? ""
                    }
                    Words {
                        x: 10
                        width: parent.width - 20
                        height: 22
                        elide: Text.ElideRight
                        text: {
                            const parts = [];
                            // (A film: how long it is, not how many pixels.)
                            if ((panel.about.duration ?? 0) > 0)
                                parts.push(Logic.clock(panel.about.duration));
                            else if ((panel.about.width ?? 0) > 0)
                                parts.push(Logic.megapixels(panel.about.width, panel.about.height));
                            if ((panel.about.width ?? 0) > 0)
                                parts.push(panel.about.width + " × " + panel.about.height);
                            parts.push(panel.about.bytes ?? "");
                            return parts.join("    ");
                        }
                    }
                    // The exposure, side by side under a line.
                    Rectangle { visible: panel.exposure.length > 0; width: parent.width; height: 1; color: Look.wellLine }
                    Row {
                        visible: panel.exposure.length > 0
                        width: parent.width
                        height: visible ? 28 : 0
                        Repeater {
                            model: panel.exposure
                            Item {
                                required property string modelData
                                required property int index
                                width: well.width / panel.exposure.length
                                height: 28
                                Rectangle { visible: parent.index > 0; width: 1; height: parent.height; color: Look.wellLine }
                                Words { anchors.centerIn: parent; text: parent.modelData; color: Look.text }
                            }
                        }
                    }
                }
            }
            Item { width: 1; height: 8 }
            // Where its file lies: a click shows it in Files.
            Words {
                width: parent.width
                elide: Text.ElideMiddle
                text: panel.about.folder ?? ""
                color: over.hovered ? Look.text : Look.second
                HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: App.reveal(panel.about.path) }
                Accessible.role: Accessible.Link
                Accessible.name: "Show in Files"
            }
        }
    }
}
