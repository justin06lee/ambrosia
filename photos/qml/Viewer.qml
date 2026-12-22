import QtQuick
import QtQuick.Window
import QtMultimedia
import Ambrosia
import Photos
import "photos.mjs" as Logic

// One picture large, over the grid: as large as fits under the bar (never
// larger than it is), then zoomed by the bar's slider, a pinch, Command
// and the wheel, or Z (to its true size and back) and moved by a drag.
// The arrows show the one before and after; Escape, Space or two clicks
// go back. Dragged while it is not zoomed, the picture goes out of the
// window as from the grid. A film shows a still of itself and is played
// over it (Qt Multimedia): Space or the bar at its foot starts and holds
// it; the bar has how far in it is, a track to drag along, what is left,
// and its sound on or off; it goes while the film plays and the pointer
// rests. A film is not zoomed. A kept thumbnail shows at once and the picture itself over it
// when it has been read.
Item {
    id: viewer

    required property var window
    required property var shelf
    readonly property int row: window.showing
    // The picture open: { path, key, stamp, width, height, favorite, … }.
    // Kept while the view fades out.
    property var photo: ({})
    readonly property real ratio: Screen.devicePixelRatio
    readonly property real wide: (photo.width ?? 0) > 0 ? photo.width : quick.implicitWidth * ratio
    readonly property real tall: (photo.height ?? 0) > 0 ? photo.height : quick.implicitHeight * ratio
    // Fitted, in the screen's pixels; shown in the window's points.
    readonly property var fitted: Logic.fit(wide, tall, flick.width * ratio, flick.height * ratio)
    readonly property real fitWidth: fitted.width / ratio
    readonly property real fitHeight: fitted.height / ratio
    // The zoom at which a pixel of the picture is a pixel of the screen,
    // and the most the slider gives.
    readonly property real actual: fitted.width > 0 ? Math.max(1, wide / fitted.width) : 1
    readonly property real most: Math.max(4, actual * 2)
    property real zoom: 1
    readonly property real place: Logic.placeOf(zoom, most)
    // A film: its player while it is open (null otherwise).
    readonly property bool film: (photo.duration ?? 0) > 0
    readonly property bool animated: !film && (photo.path ?? "").toLowerCase().endsWith(".gif")
    property bool editing: false
    readonly property url editedSource: {
        Library.revision;
        return !film && !animated && (photo.path ?? "") !== "" ? Library.editedUrl(photo.path) : "";
    }
    readonly property var player: screen.item !== null ? screen.item.player : null
    readonly property bool playing: player !== null && player.playbackState === MediaPlayer.PlayingState
    property bool muted: false
    property real volume: 1.0
    property bool looping: Prefs.loopVideo
    function togglePlay() {
        if (player === null)
            return;
        if (playing)
            player.pause();
        else
            player.play();
        stir();
    }

    function refresh() {
        if (row >= 0)
            photo = shelf.get(row);
    }
    onRowChanged: {
        refresh();
        zoom = 1;
    }
    onVisibleChanged: if (!visible) { photo = ({}); editing = false; }
    Connections {
        target: viewer.shelf
        function onRefilled() { viewer.refresh(); }
        function onDataChanged() { viewer.refresh(); }
    }

    // Zooms about a point of the view (its middle, unless said).
    function zoomTo(next, px, py) {
        const to = Math.max(1, Math.min(most, next));
        if (fitWidth <= 0 || to === zoom || film)
            return;
        const x = px ?? flick.width / 2, y = py ?? flick.height / 2;
        const w0 = fitWidth * zoom, h0 = fitHeight * zoom;
        const fx = (flick.contentX + x - Math.max(0, (flick.width - w0) / 2)) / w0;
        const fy = (flick.contentY + y - Math.max(0, (flick.height - h0) / 2)) / h0;
        zoom = to;
        const w1 = fitWidth * to, h1 = fitHeight * to;
        flick.contentX = Math.max(0, Math.min(Math.max(0, w1 - flick.width), fx * w1 + Math.max(0, (flick.width - w1) / 2) - x));
        flick.contentY = Math.max(0, Math.min(Math.max(0, h1 - flick.height), fy * h1 + Math.max(0, (flick.height - h1) / 2) - y));
    }
    function zoomBy(factor) {
        zoomTo(zoom * factor);
    }
    function setPlace(place) {
        zoomTo(Logic.zoomAt(place, most));
    }
    // Z: to the picture's true size (twice, for one that already fits at
    // it), and back.
    function toggleActual() {
        zoomTo(zoom > 1.01 ? 1 : actual > 1.05 ? actual : 2);
    }

    Rectangle { anchors.fill: parent; color: Look.ground }

    Flickable {
        id: flick
        y: Look.toolbar
        width: parent.width - (viewer.editing && !viewer.film && !viewer.animated ? editPanel.width : 0)
        height: parent.height - y - (filmstrip.shown && viewer.shelf.count > 1 ? filmstrip.reservedHeight : 0)
        contentWidth: Math.max(width, viewer.fitWidth * viewer.zoom)
        contentHeight: Math.max(height, viewer.fitHeight * viewer.zoom)
        boundsBehavior: Flickable.StopAtBounds
        interactive: viewer.zoom > 1
        clip: true

        Item {
            id: picture
            x: Math.round(Math.max(0, (flick.width - width) / 2))
            y: Math.round(Math.max(0, (flick.height - height) / 2))
            width: viewer.fitWidth * viewer.zoom
            height: viewer.fitHeight * viewer.zoom

            Image {
                id: quick
                anchors.fill: parent
                source: viewer.photo.key !== undefined ? "image://photo/1024/" + viewer.photo.key : ""
                asynchronous: true
                fillMode: Image.PreserveAspectFit
            }
            Image {
                id: whole
                anchors.fill: parent
                // (A film's still is the kept one: it plays over it; animated GIFs use AnimatedImage below.)
                source: viewer.editedSource.toString() !== "" ? viewer.editedSource
                      : (viewer.photo.key !== undefined && !viewer.film && !viewer.animated ? "image://photo/0/" + viewer.photo.key : "")
                cache: viewer.editedSource.toString() === ""
                // (No picture is drawn from more than this.)
                sourceSize: Qt.size(8192, 8192)
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                mipmap: true
                opacity: status === Image.Ready ? 1 : 0
            }
            // Animated GIF playback over the initial thumbnail.
            Loader {
                id: gifLoader
                anchors.fill: parent
                active: viewer.animated && viewer.visible && (viewer.photo.path ?? "") !== ""
                sourceComponent: AnimatedImage {
                    anchors.fill: parent
                    source: viewer.photo.path !== undefined ? Library.addresses([viewer.photo.path])[0] : ""
                    playing: viewer.visible
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    asynchronous: true
                }
            }
            // A film, over its still once it has a frame of its own.
            Loader {
                id: screen
                anchors.fill: parent
                active: viewer.film && viewer.visible
                sourceComponent: Item {
                    property alias player: player
                    MediaPlayer {
                        id: player
                        source: viewer.photo.path !== undefined ? Library.addresses([viewer.photo.path])[0] : ""
                        loops: viewer.looping ? MediaPlayer.Infinite : 1
                        videoOutput: output
                        audioOutput: AudioOutput {
                            muted: viewer.muted
                            volume: viewer.volume
                        }
                    }
                    VideoOutput {
                        id: output
                        anchors.fill: parent
                        visible: player.playbackState !== MediaPlayer.StoppedState || player.position > 0
                    }
                }
            }
        }
    }

    // The pointer moved, or a key was used: the film's bar shows for a
    // while.
    property bool stirred: true
    function stir() {
        stirred = true;
        calm.restart();
    }
    Timer {
        id: calm
        interval: 2500
        onTriggered: viewer.stirred = false
    }
    HoverHandler {
        enabled: viewer.film
        // (Only when it has really moved: while a film plays Qt says the
        // point again with every frame.)
        property point last
        onPointChanged: {
            const now = point.position;
            if (Math.abs(now.x - last.x) > 1 || Math.abs(now.y - last.y) > 1) {
                last = now;
                viewer.stir();
            }
        }
    }
    Rectangle {
        id: bar
        readonly property real length: viewer.player !== null ? Math.max(viewer.player.duration, viewer.photo.duration ?? 0) : 0
        readonly property real at: viewer.player !== null ? viewer.player.position : 0
        visible: viewer.film && opacity > 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 22
        width: Math.min(parent.width - 48, 540)
        height: 44
        radius: 22
        color: "#b8242424"
        border.width: 1
        border.color: "#24ffffff"
        opacity: !viewer.playing || viewer.stirred || over.hovered || scrub.pressed || volScrub.pressed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        HoverHandler { id: over }

        component Press: Item {
            id: press
            property string glyph
            property string name
            property bool lit: false
            signal pressed()
            width: 38
            height: 44
            Accessible.role: Accessible.Button
            Accessible.name: name
            Rectangle {
                anchors.centerIn: parent
                width: 30
                height: 30
                radius: 15
                color: press.lit ? "#cc0a84ff" : (area.pressed ? "#33ffffff" : area.containsMouse ? "#1affffff" : "transparent")
            }
            Glyph {
                anchors.centerIn: parent
                name: press.glyph
                size: 18
                color: "white"
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                onClicked: press.pressed()
            }
        }
        component Time: Label {
            width: 44
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 12
            font.weight: 500
            font.features: ({ "tnum": 1 })
            color: "white"
        }

        Press {
            id: play
            x: 4
            glyph: viewer.playing ? "pause" : "play"
            name: viewer.playing ? "Pause" : "Play"
            onPressed: viewer.togglePlay()
        }
        Time {
            id: gone
            x: play.x + play.width
            horizontalAlignment: Text.AlignRight
            text: Logic.clock(bar.at)
        }
        // The track: how far in, and a drag along it.
        Item {
            id: track
            x: gone.x + gone.width + 10
            width: remaining.x - 10 - x
            height: parent.height
            Accessible.role: Accessible.Slider
            Accessible.name: "Position"
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 4
                radius: 2
                color: "#52ffffff"
                Rectangle {
                    width: bar.length > 0 ? Math.round(parent.width * Math.min(1, bar.at / bar.length)) : 0
                    height: parent.height
                    radius: 2
                    color: "white"
                }
            }
            Rectangle {
                x: (bar.length > 0 ? (parent.width - width) * Math.min(1, bar.at / bar.length) : 0)
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 12
                radius: 6
                color: "white"
            }
            MouseArea {
                id: scrub
                anchors.fill: parent
                anchors.margins: -4
                function seek(x) {
                    if (viewer.player !== null && bar.length > 0)
                        viewer.player.position = Math.round(Math.max(0, Math.min(1, (x - 4) / track.width)) * bar.length);
                }
                onPressed: (mouse) => seek(mouse.x)
                onPositionChanged: (mouse) => { if (pressed) seek(mouse.x); }
            }
        }
        Time {
            id: remaining
            x: loopBtn.x - width - 2
            text: "−" + Logic.clock(Math.max(0, bar.length - bar.at))
        }
        Press {
            id: loopBtn
            x: sound.x - width
            glyph: "repeat"
            name: viewer.looping ? "Disable Loop" : "Loop Video"
            lit: viewer.looping
            onPressed: {
                Prefs.loopVideo = !Prefs.loopVideo;
                viewer.stir();
            }
        }
        Press {
            id: sound
            x: volTrack.x - width - 2
            glyph: viewer.muted || viewer.volume <= 0.001 ? "speakerOff" : "speaker"
            name: viewer.muted ? "Unmute" : "Mute"
            onPressed: {
                viewer.muted = !viewer.muted;
                viewer.stir();
            }
        }
        // Inline macOS 27.3 volume slider inside the video transport pill.
        Item {
            id: volTrack
            x: parent.width - width - 16
            width: 56
            height: parent.height
            Accessible.role: Accessible.Slider
            Accessible.name: "Volume"
            readonly property real shownVol: viewer.muted ? 0 : viewer.volume
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 4
                radius: 2
                color: "#52ffffff"
                Rectangle {
                    width: Math.round(parent.width * volTrack.shownVol)
                    height: parent.height
                    radius: 2
                    color: "white"
                }
            }
            Rectangle {
                x: (parent.width - width) * volTrack.shownVol
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                radius: 5
                color: "white"
            }
            MouseArea {
                id: volScrub
                anchors.fill: parent
                anchors.margins: -4
                function setVol(mx) {
                    const v = Math.max(0, Math.min(1, (mx - 4) / volTrack.width));
                    viewer.volume = v;
                    viewer.muted = (v <= 0.001);
                    viewer.stir();
                }
                onPressed: (mouse) => setVol(mouse.x)
                onPositionChanged: (mouse) => { if (pressed) setVol(mouse.x); }
            }
        }
    }

    ViewerFilmstrip {
        id: filmstrip
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        z: 2
        model: viewer.shelf
        currentRow: viewer.row
        shown: Prefs.showThumbnails && !viewer.film && viewer.zoom <= 1.01
        onSelected: (nextRow) => {
            if (nextRow >= 0 && nextRow < viewer.shelf.count)
                viewer.window.showing = nextRow;
        }
    }

    PinchHandler {
        target: null
        onScaleChanged: (delta) => viewer.zoomTo(viewer.zoom * delta, centroid.position.x, centroid.position.y - Look.toolbar)
    }
    WheelHandler {
        acceptedModifiers: Qt.ControlModifier
        onWheel: (event) => viewer.zoomTo(viewer.zoom * Math.pow(1.002, event.angleDelta.y), point.position.x, point.position.y - Look.toolbar)
    }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onDoubleTapped: viewer.window.closeViewer()
    }
    DragHandler {
        target: null
        enabled: viewer.zoom <= 1
        onActiveChanged: {
            if (active)
                viewer.window.startDrag(viewer.row);
            else
                viewer.window.dragWanted = false;
        }
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: viewer.window.menuAt(viewer.row)
    }
    EditPanel {
        id: editPanel
        visible: viewer.editing && !viewer.film && !viewer.animated && (viewer.photo.path ?? "") !== ""
        anchors.right: parent.right
        y: Look.toolbar
        height: parent.height - y
        photoPath: viewer.photo.path ?? ""
        onCloseRequested: viewer.editing = false
    }
}
