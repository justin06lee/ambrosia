import QtQuick
import QtMultimedia
import Ambrosia

// The preview pane on the right of the gallery view (View > Show Preview,
// ⇧⌘P): the item selected, its name, kind and size, then its Information
// (dates, a picture's Dimensions and Resolution, Show More) and Tags, and
// the quick actions at the foot. Placed on Finder's measurements, from the
// window's top.
Item {
    id: preview

    required property var finder
    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("Preview pane")
    readonly property var info: finder.shownInfo
    readonly property bool one: finder.selectedCount === 1
    // Read again whenever the selection is set again, as after a rename.
    readonly property var times: (finder.shownRevision, finder.shownRow >= 0 && finder.selected ? finder.model.timesAt(finder.shownRow) : ({}))
    // The item was written to (a picture turned): what was read of it is old.
    Connections {
        target: preview.finder
        function onShownRevisionChanged() { fileInfo.refresh() }
    }
    readonly property var dates: [[qsTr("Created"), times.created], [qsTr("Modified"), times.modified], [qsTr("Last opened"), times.opened]]
    // Only while the pane shows in Gallery view (Icon/List keep their own inline
    // RenameField, avoiding focus conflict).
    readonly property bool renaming: finder.view === "gallery" && finder.previewShown && one && finder.renaming && finder.editing.toString() === (info.url ?? "").toString()
    readonly property bool largeHero: finder.view !== "gallery"
    readonly property real heroShift: largeHero ? 124 : 0

    QtObject {
        id: nameStyle
        readonly property int size: 15
        readonly property int weight: 600
        readonly property real tracking: 0
    }
    ItemInfo {
        id: fileInfo
        url: preview.one ? preview.info.url ?? "" : ""
    }
    readonly property bool isVideo: preview.one && fileInfo.preview === "video"
    readonly property bool isAudio: preview.one && fileInfo.preview === "audio"
    readonly property bool isMedia: isVideo || isAudio
    readonly property bool mediaPlaying: previewPlayer.playbackState === MediaPlayer.PlayingState
    onVisibleChanged: if (!visible) previewPlayer.stop()
    MediaPlayer {
        id: previewPlayer
        source: preview.visible && preview.isMedia ? (preview.info.url ?? "") : ""
        audioOutput: AudioOutput {}
        videoOutput: previewVideoOut
        onSourceChanged: stop()
    }

    // The pane's tinted fill above, and macOS 26's subtle contrasted Quick Actions
    // footer strip below with a delicate 0.5 pt hairline divider.
    Rectangle {
        y: 0.5 // inside the window's rim
        width: parent.width - 0.5
        height: parent.height - Finder.previewPaneFoot - y
        radius: Finder.windowRadius - 0.5
        color: Finder.previewPaneFill
        Rectangle { width: parent.radius; height: parent.height; color: parent.color }
        Rectangle { y: parent.radius; width: parent.width; height: parent.height - y; color: parent.color }
    }
    Rectangle {
        y: parent.height - Finder.previewPaneFoot
        width: parent.width - 0.5
        height: Finder.previewPaneFoot - 0.5
        radius: Finder.windowRadius - 0.5
        color: Finder.previewPaneFootFill
        Rectangle { width: parent.width; height: parent.radius; color: parent.color }
        Rectangle { width: parent.radius; height: parent.height; color: parent.color }
    }
    Rectangle {
        x: 0
        y: 0
        width: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
        height: parent.height
        color: Finder.previewPaneBorder
    }

    // Empty selection fallback (Icon/List Show Preview with nothing chosen):
    // show the open folder's icon, name, and item count.
    Column {
        visible: preview.info.url === undefined
        anchors.horizontalCenter: parent.horizontalCenter
        y: 86
        width: parent.width - 28
        spacing: 8
        Thumbnail {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 84
            height: 84
            url: preview.finder.url
            source: ""
            isDir: true
            badge: ""
            tint: ""
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            style: nameStyle
            text: preview.finder.title || qsTr("Files")
            elide: Text.ElideMiddle
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 12
            color: Theme.color.label.secondary
            text: {
                const n = preview.finder.model ? preview.finder.model.count : 0;
                return n === 1 ? qsTr("1 item") : qsTr("%1 items").arg(n);
            }
        }
    }

    Item {
        visible: preview.info.url !== undefined
        anchors.fill: parent

        Flickable {
            x: 0
            y: 0
            width: parent.width
            height: Math.max(0, parent.height - Finder.previewPaneFoot)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: width
            contentHeight: Math.max(height, detailsBlock.visible ? detailsBlock.implicitHeight : (Finder.previewPaneKindBase + preview.heroShift + 24))

            Item {
                id: heroFrame
                x: preview.largeHero ? Math.round((preview.width - width) / 2) : Finder.previewPaneIconX
                y: preview.largeHero ? 68 : Finder.previewPaneIconY
                width: preview.largeHero ? 148 : Finder.previewPaneIcon
                height: preview.largeHero ? 116 : Finder.previewPaneIcon

                Thumbnail {
                    anchors.fill: parent
                    visible: !(preview.isVideo && preview.mediaPlaying)
                    url: preview.info.url ?? ""
                    source: preview.info.thumb ?? ""
                    isDir: preview.info.isDir ?? false
                    badge: preview.info.badge ?? ""
                    tint: preview.info.isDir && preview.info.tags?.length > 0 ? preview.info.tags[0] : ""
                }
                Rectangle {
                    visible: preview.isVideo && preview.mediaPlaying
                    anchors.fill: parent
                    radius: 6
                    color: "#000000"
                    clip: true
                    VideoOutput {
                        id: previewVideoOut
                        anchors.fill: parent
                        fillMode: VideoOutput.PreserveAspectFit
                    }
                }
                Rectangle {
                    visible: preview.isMedia && (heroHover.containsMouse || !preview.mediaPlaying)
                    anchors.centerIn: parent
                    width: preview.largeHero ? 38 : 26
                    height: width
                    radius: width / 2
                    color: Qt.rgba(0, 0, 0, 0.58)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.28)
                    Accessible.role: Accessible.Button
                    Accessible.name: preview.mediaPlaying ? qsTr("Pause preview") : qsTr("Play preview")
                    Label {
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: preview.mediaPlaying ? 0 : 1
                        text: preview.mediaPlaying ? "❚❚" : "▶"
                        font.pixelSize: preview.largeHero ? 14 : 10
                        color: "#ffffff"
                    }
                }
                Rectangle {
                    visible: preview.isMedia && previewPlayer.duration > 0 && (preview.mediaPlaying || previewPlayer.position > 0)
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 4 }
                    height: 3
                    radius: 2
                    color: Qt.rgba(1, 1, 1, 0.28)
                    Rectangle {
                        width: Math.max(0, Math.min(parent.width, parent.width * (previewPlayer.position / Math.max(1, previewPlayer.duration))))
                        height: parent.height
                        radius: 2
                        color: "#ffffff"
                    }
                }
                MouseArea {
                    id: heroHover
                    anchors.fill: parent
                    enabled: preview.isMedia
                    hoverEnabled: true
                    cursorShape: preview.isMedia ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (preview.mediaPlaying)
                            previewPlayer.pause();
                        else
                            previewPlayer.play();
                    }
                }
            }
            Label {
                id: name
                visible: !preview.renaming
                x: preview.largeHero ? Finder.previewPaneTextX : Finder.previewPaneNameX
                y: Finder.previewPaneNameBase + preview.heroShift - baselineOffset
                width: preview.width - x - 12
                style: nameStyle
                color: Finder.previewPrimaryInk
                text: preview.one ? (preview.info.displayName || preview.info.name || "") : qsTr("%1 items").arg(preview.finder.selectedCount)
                elide: Text.ElideMiddle
            }
            Loader {
                active: preview.renaming
                x: name.x - 5
                y: name.y - 2
                width: Math.min(item ? item.implicitWidth : 0, preview.width - x - 8)
                sourceComponent: RenameField {
                    finder: preview.finder
                    name: preview.info.name ?? ""
                    isDir: preview.info.isDir ?? false
                    style: nameStyle
                }
            }
            Label {
                visible: preview.one
                x: preview.largeHero ? Finder.previewPaneTextX : Finder.previewPaneNameX
                y: Finder.previewPaneKindBase + preview.heroShift - baselineOffset
                width: preview.width - x - 12
                font.pixelSize: 13
                text: [preview.info.kind, preview.info.sizeText].filter(s => s && s !== "--").join(" - ")
                elide: Text.ElideRight
                color: Finder.previewKindInk
            }

            PreviewDetails {
                id: detailsBlock
                visible: preview.one
                width: parent.width
                finder: preview.finder
                item: fileInfo
                infoBase: Finder.previewPaneInfoBase + preview.heroShift
                dates: preview.dates
                fieldFill: Finder.columnGround
            }
        }
        QuickActions {
            visible: preview.one
            y: parent.height - Finder.previewPaneFoot
            width: parent.width
            name: preview.info.name ?? ""
            picture: fileInfo.preview === "image"
            item: preview.info.url ?? ""
            finder: preview.finder
        }
    }
}
