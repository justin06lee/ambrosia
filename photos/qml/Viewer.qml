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
    readonly property real ratio: Math.max(0.5, Screen.devicePixelRatio || 1)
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
    property bool comparing: false
    property string retryOpenedKey: ""
    function maybeRetryFailedEdit() {
        const p = String(photo.path ?? "");
        if (row >= 0 && p !== "" && !film && !animated) {
            const key = row + ":" + p;
            if (retryOpenedKey !== key) {
                retryOpenedKey = key;
                if (typeof Library.retryFailedEdit === "function")
                    Library.retryFailedEdit(p);
            }
        }
    }
    onPhotoChanged: {
        comparing = false;
        maybeRetryFailedEdit();
    }
    onEditingChanged: if (!editing) comparing = false
    readonly property url editedSource: {
        Library.revision;
        return !film && !animated && (photo.path ?? "") !== "" ? Library.editedUrl(photo.path) : "";
    }
    readonly property string editError: {
        Library.revision;
        return !film && !animated && (photo.path ?? "") !== "" ? Library.editRenderError(photo.path) : "";
    }
    readonly property var player: screen.item !== null ? screen.item.player : null
    readonly property bool playing: player !== null && player.playbackState === MediaPlayer.PlayingState
    readonly property bool inPip: window.pipActive && window.pipPath === (photo.path ?? "")
    property bool muted: false
    property real volume: 1.0
    property bool looping: Prefs.loopVideo
    property real playbackRate: 1.0
    property bool trimming: false
    property real trimStart: 0
    property real trimEnd: 0
    function enterPip() {
        if (!film || !photo.path)
            return;
        const url = Library.addresses([photo.path])[0] ?? "";
        if (!url)
            return;
        const pos = player !== null ? player.position : 0;
        const wasPlaying = playing;
        if (player !== null && wasPlaying)
            player.pause();
        window.openPip(url, photo.path, pos, wasPlaying || pos === 0, muted, volume, playbackRate);
    }
    function resumeFromPip(pos, shouldPlay) {
        if (!film || player === null)
            return;
        player.position = Math.max(0, pos);
        if (shouldPlay)
            player.play();
        else
            player.pause();
        stir();
    }
    function beginTrim() {
        const dur = bar.length;
        if (!film || dur <= 250)
            return;
        trimStart = 0;
        trimEnd = dur;
        trimming = true;
        stir();
    }
    function commitTrim() {
        if (!trimming || !photo.path)
            return;
        const clamped = Logic.clampTrimRange(trimStart, trimEnd, bar.length);
        if (clamped.end <= clamped.start)
            return;
        if (player && playing)
            player.pause();
        Library.trimVideo(photo.path, clamped.start, clamped.end, false);
        trimming = false;
    }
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
        if (row < 0)
            retryOpenedKey = "";
        refresh();
        if (row >= 0)
            maybeRetryFailedEdit();
        zoom = 1;
        playbackRate = 1.0;
        trimming = false;
    }
    onVisibleChanged: if (!visible) { photo = ({}); retryOpenedKey = ""; editing = false; trimming = false; playbackRate = 1.0; }
    Connections {
        target: viewer.shelf
        function onRefilled() { viewer.refresh(); }
        function onDataChanged() { viewer.refresh(); }
    }

    // Zooms about a point of the view (its middle, unless said).
    function zoomTo(next, px, py) {
        if (!Number.isFinite(next))
            return;
        const to = Math.max(1, Math.min(most, next));
        if (fitWidth <= 0 || fitHeight <= 0 || to === zoom || film)
            return;
        const x = px ?? flick.width / 2, y = py ?? flick.height / 2;
        const w0 = fitWidth * zoom, h0 = fitHeight * zoom;
        if (w0 <= 0 || h0 <= 0)
            return;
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

    // Visible warning pill when saved edits fail to render so the viewer never
    // silently shows the unedited original as if it were the edited photo.
    Rectangle {
        visible: viewer.editError !== ""
        z: 15
        anchors.horizontalCenter: parent.horizontalCenter
        y: Look.toolbar + 10
        width: editErrLabel.implicitWidth + 20
        height: 26
        radius: 13
        color: Qt.rgba(0.12, 0.12, 0.14, 0.84)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.18)
        Text {
            id: editErrLabel
            anchors.centerIn: parent
            text: viewer.editError
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: "#ffffff"
        }
    }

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
                source: (!viewer.comparing && viewer.editedSource.toString() !== "") ? viewer.editedSource
                      : (viewer.photo.key !== undefined && !viewer.film && !viewer.animated ? "image://photo/0/" + viewer.photo.key : "")
                cache: viewer.comparing || viewer.editedSource.toString() === ""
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
                    source: (viewer.photo.path ?? "") !== "" ? (Library.addresses([viewer.photo.path])[0] ?? "") : ""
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
                        source: (viewer.photo.path ?? "") !== "" ? (Library.addresses([viewer.photo.path])[0] ?? "") : ""
                        loops: viewer.looping ? MediaPlayer.Infinite : 1
                        playbackRate: viewer.playbackRate
                        videoOutput: output
                        audioOutput: AudioOutput {
                            muted: viewer.muted
                            volume: viewer.volume
                        }
                        onSourceChanged: {
                            if (Prefs.autoplay && !viewer.inPip && String(source) !== "")
                                play();
                        }
                        Component.onCompleted: {
                            if (Prefs.autoplay && !viewer.inPip && String(source) !== "")
                                play();
                        }
                    }
                    VideoOutput {
                        id: output
                        anchors.fill: parent
                        visible: !viewer.inPip && (player.playbackState !== MediaPlayer.StoppedState || player.position > 0)
                    }
                }
            }
        }
    }

    // Centered overlay when this video is currently playing in Picture in Picture.
    Rectangle {
        visible: viewer.film && viewer.inPip
        anchors.centerIn: flick
        width: 268
        height: 82
        radius: 16
        color: "#cc1e1e1e"
        border.width: 1
        border.color: "#2effffff"
        z: 3

        Column {
            anchors.centerIn: parent
            spacing: 10
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Playing in Picture in Picture")
                font.pixelSize: 13
                font.weight: 600
                color: "white"
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 138
                height: 26
                radius: 13
                color: retPipMa.pressed ? "#55ffffff" : retPipMa.containsMouse ? "#38ffffff" : "#26ffffff"
                Label { anchors.centerIn: parent; text: qsTr("Return to Window"); font.pixelSize: 12; font.weight: 500; color: "white" }
                MouseArea {
                    id: retPipMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: viewer.window.exitPip()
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
        id: trimBar
        visible: viewer.film && viewer.trimming
        anchors.horizontalCenter: parent.horizontalCenter
        y: bar.y - height - 10
        width: Math.min(parent.width - 48, 560)
        height: 44
        radius: 14
        color: "#d4202020"
        border.width: 1
        border.color: "#33ffffff"

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 11
            font.weight: 600
            font.features: ({ "tnum": 1 })
            color: "#ffd60a"
            text: Logic.clock(viewer.trimStart) + " – " + Logic.clock(viewer.trimEnd)
        }
        Item {
            id: trimTrack
            anchors.left: parent.left
            anchors.leftMargin: 116
            anchors.right: parent.right
            anchors.rightMargin: 128
            height: parent.height
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            readonly property real dur: Math.max(1, bar.length)
            readonly property real sx: Math.round(width * Math.max(0, Math.min(1, viewer.trimStart / dur)))
            readonly property real ex: Math.round(width * Math.max(0, Math.min(1, viewer.trimEnd / dur)))

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 18
                radius: 4
                color: "#38ffffff"
            }
            Rectangle {
                x: trimTrack.sx
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(12, trimTrack.ex - trimTrack.sx)
                height: 22
                radius: 4
                color: "#33ffd60a"
                border.width: 2
                border.color: "#ffd60a"
            }
            // Start handle
            Rectangle {
                x: Math.max(0, trimTrack.sx - 5)
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 24
                radius: 4
                color: "#ffd60a"
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    onPositionChanged: (mouse) => {
                        if (!pressed) return;
                        const pt = mapToItem(trimTrack, mouse.x, 0).x;
                        const ms = Math.round(Math.max(0, Math.min(1, pt / Math.max(1, trimTrack.width))) * trimTrack.dur);
                        const clamped = Logic.clampTrimRange(ms, viewer.trimEnd, trimTrack.dur);
                        viewer.trimStart = clamped.start;
                        if (viewer.player) viewer.player.position = clamped.start;
                    }
                }
            }
            // End handle
            Rectangle {
                x: Math.min(trimTrack.width - width, trimTrack.ex - 5)
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 24
                radius: 4
                color: "#ffd60a"
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    onPositionChanged: (mouse) => {
                        if (!pressed) return;
                        const pt = mapToItem(trimTrack, mouse.x, 0).x;
                        const ms = Math.round(Math.max(0, Math.min(1, pt / Math.max(1, trimTrack.width))) * trimTrack.dur);
                        const clamped = Logic.clampTrimRange(viewer.trimStart, ms, trimTrack.dur);
                        viewer.trimEnd = clamped.end;
                        if (viewer.player) viewer.player.position = clamped.end;
                    }
                }
            }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 66
            anchors.verticalCenter: parent.verticalCenter
            width: 52; height: 24; radius: 12
            color: cancelTrimMa.pressed ? "#44ffffff" : "#26ffffff"
            Label { anchors.centerIn: parent; text: qsTr("Cancel"); font.pixelSize: 11; color: "white" }
            MouseArea { id: cancelTrimMa; anchors.fill: parent; onClicked: viewer.trimming = false }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 48; height: 24; radius: 12
            color: applyTrimMa.pressed ? "#d4b000" : "#ffd60a"
            Label { anchors.centerIn: parent; text: qsTr("Trim"); font.pixelSize: 11; font.weight: 700; color: "#1c1c1e" }
            MouseArea { id: applyTrimMa; anchors.fill: parent; onClicked: viewer.commitTrim() }
        }
    }

    Rectangle {
        id: bar
        // Keep video transport bar strictly physical LTR in Arabic RTL (play/scrub timeline/volume).
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        readonly property real length: viewer.player !== null ? Math.max(viewer.player.duration, viewer.photo.duration ?? 0) : 0
        readonly property real at: viewer.player !== null ? viewer.player.position : 0
        visible: viewer.film && !viewer.inPip && opacity > 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 22
        width: Math.min(parent.width - 48, 680)
        height: 44
        radius: 22
        color: "#b8242424"
        border.width: 1
        border.color: "#24ffffff"
        opacity: !viewer.playing || viewer.stirred || viewer.trimming || over.hovered || scrub.pressed || volScrub.pressed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200 } }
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
            name: viewer.playing ? qsTr("Pause") : qsTr("Play")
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
            Accessible.name: qsTr("Position")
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
                        viewer.player.position = Math.round(Math.max(0, Math.min(1, (x - 4) / Math.max(1, track.width))) * bar.length);
                }
                onPressed: (mouse) => seek(mouse.x)
                onPositionChanged: (mouse) => { if (pressed) seek(mouse.x); }
            }
        }
        Time {
            id: remaining
            x: speedBtn.x - width - 4
            text: "−" + Logic.clock(Math.max(0, bar.length - bar.at))
        }
        Item {
            id: speedBtn
            x: trimBtn.x - width - 2
            width: 38
            height: 44
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Playback Speed")
            Rectangle {
                anchors.centerIn: parent
                width: 34; height: 24; radius: 12
                color: viewer.playbackRate !== 1.0 ? "#cc0a84ff" : (speedMa.pressed ? "#33ffffff" : speedMa.containsMouse ? "#1affffff" : "transparent")
            }
            Label {
                anchors.centerIn: parent
                text: Logic.formatSpeed(viewer.playbackRate)
                font.pixelSize: 11
                font.weight: 600
                color: "white"
            }
            MouseArea {
                id: speedMa
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    viewer.playbackRate = Logic.nextChoice(Logic.videoSpeeds, viewer.playbackRate);
                    viewer.stir();
                }
            }
        }
        Item {
            id: trimBtn
            x: pipBtn.x - width - 2
            width: 40
            height: 44
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Trim Video")
            Rectangle {
                anchors.centerIn: parent
                width: 36; height: 24; radius: 12
                color: viewer.trimming ? "#ffd60a" : (trimMa.pressed ? "#33ffffff" : trimMa.containsMouse ? "#1affffff" : "transparent")
            }
            Label {
                anchors.centerIn: parent
                text: qsTr("Trim")
                font.pixelSize: 11
                font.weight: 600
                color: viewer.trimming ? "#1c1c1e" : "white"
            }
            MouseArea {
                id: trimMa
                anchors.fill: parent
                hoverEnabled: true
                onClicked: viewer.trimming ? (viewer.trimming = false) : viewer.beginTrim()
            }
        }
        Press {
            id: pipBtn
            x: loopBtn.x - width
            glyph: "pip"
            name: viewer.inPip ? qsTr("Exit Picture in Picture") : qsTr("Picture in Picture")
            lit: viewer.inPip
            onPressed: viewer.inPip ? viewer.window.exitPip() : viewer.enterPip()
        }
        Press {
            id: loopBtn
            x: sound.x - width
            glyph: "repeat"
            name: viewer.looping ? qsTr("Disable Loop") : qsTr("Loop Video")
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
            name: viewer.muted ? qsTr("Unmute") : qsTr("Mute")
            onPressed: {
                viewer.muted = !viewer.muted;
                viewer.stir();
            }
        }
        // Inline macOS 27.3 volume slider inside the video transport pill.
        Item {
            id: volTrack
            anchors.right: parent.right
            anchors.rightMargin: 16
            width: 56
            height: parent.height
            Accessible.role: Accessible.Slider
            Accessible.name: qsTr("Volume")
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
                    const v = Math.max(0, Math.min(1, (mx - 4) / Math.max(1, volTrack.width)));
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
        shown: viewer.visible && Prefs.showThumbnails && !viewer.film && viewer.zoom <= 1.01
        onSelected: (nextRow) => {
            if (nextRow >= 0 && nextRow < viewer.shelf.count)
                viewer.window.showing = nextRow;
        }
    }

    PinchHandler {
        target: null
        onScaleChanged: (delta) => {
            if (Number.isFinite(delta) && delta > 0)
                viewer.zoomTo(viewer.zoom * delta, centroid.position.x, centroid.position.y - Look.toolbar);
        }
    }
    WheelHandler {
        acceptedModifiers: Qt.ControlModifier
        onWheel: (event) => viewer.zoomTo(viewer.zoom * Math.pow(1.002, event.angleDelta.y), point.position.x, point.position.y - Look.toolbar)
    }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onDoubleTapped: (pt) => {
            if (pt.position.y < Look.toolbar)
                return;
            if (editPanel.visible && pt.position.x >= editPanel.x)
                return;
            if (filmstrip.shown && viewer.shelf.count > 1 && pt.position.y >= viewer.height - filmstrip.reservedHeight - 8)
                return;
            if (viewer.film && pt.position.y >= viewer.height - 80)
                return;
            viewer.window.closeViewer();
        }
    }
    DragHandler {
        target: null
        enabled: viewer.zoom <= 1 && !viewer.editing
        onActiveChanged: {
            if (active)
                viewer.window.startDrag(viewer.row);
            else
                viewer.window.dragWanted = false;
        }
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: (pt) => {
            if (editPanel.visible && pt.position.x >= editPanel.x)
                return;
            viewer.window.menuAt(viewer.row);
        }
    }
    // Floating macOS Photos "ORIGINAL" pill while holding Compare / M.
    Rectangle {
        visible: viewer.comparing && viewer.editedSource.toString() !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: editPanel.visible ? -editPanel.width / 2 : 0
        y: Look.toolbar + 14
        z: 4
        width: origLbl.implicitWidth + 24
        height: 24
        radius: 12
        color: "#cc1e1e1e"
        border.width: 0.5
        border.color: "#44ffffff"
        Label {
            id: origLbl
            anchors.centerIn: parent
            text: qsTr("ORIGINAL")
            font.pixelSize: 11
            font.weight: 600
            font.letterSpacing: 0.8
            color: "#ffffff"
        }
    }

    // Transient Live Text / Copy Subject confirmation toast (0 px when idle).
    property string toastText: ""
    Timer {
        id: toastTimer
        interval: 2200
        onTriggered: viewer.toastText = ""
    }
    function flashToast(msg) {
        toastText = msg;
        toastTimer.restart();
    }
    Rectangle {
        visible: viewer.toastText !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: editPanel.visible ? -editPanel.width / 2 : 0
        y: Look.toolbar + 14
        z: 5
        width: toastLbl.implicitWidth + 24
        height: 26
        radius: 13
        color: "#d91e1e1e"
        border.width: 0.5
        border.color: "#44ffffff"
        Label {
            id: toastLbl
            anchors.centerIn: parent
            text: viewer.toastText
            font.pixelSize: 12
            font.weight: 500
            color: "#ffffff"
        }
    }

    // macOS 27 Photos bottom-right hover Live Text & Copy Subject pills (0 px at rest).
    HoverHandler { id: viewerHover }
    Row {
        visible: Prefs.visualSearch && !viewer.film && !viewer.animated && !viewer.editing && (viewer.photo.path ?? "") !== "" && viewerHover.hovered
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: (filmstrip.shown && viewer.shelf.count > 1 ? filmstrip.reservedHeight : 0) + 16
        z: 4
        spacing: 8

        Rectangle {
            width: subjLbl.implicitWidth + 20
            height: 28
            radius: 14
            color: subjMa.pressed ? "#e63a3a3c" : subjMa.containsMouse ? "#d92c2c2e" : "#b81c1c1e"
            border.width: 0.5
            border.color: "#3dffffff"
            Label {
                id: subjLbl
                anchors.centerIn: parent
                text: qsTr("Copy Subject")
                font.pixelSize: 12
                font.weight: 500
                color: "#ffffff"
            }
            MouseArea {
                id: subjMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!viewer.photo.path)
                        return;
                    const ok = App.copySubject(viewer.photo.path);
                    viewer.flashToast(ok ? "Copied Subject" : "Could Not Extract Subject");
                }
            }
        }
        Rectangle {
            width: ocrLbl.implicitWidth + 20
            height: 28
            radius: 14
            color: ocrMa.pressed ? "#e63a3a3c" : ocrMa.containsMouse ? "#d92c2c2e" : "#b81c1c1e"
            border.width: 0.5
            border.color: "#3dffffff"
            Label {
                id: ocrLbl
                anchors.centerIn: parent
                text: qsTr("Live Text")
                font.pixelSize: 12
                font.weight: 500
                color: "#ffffff"
            }
            MouseArea {
                id: ocrMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!viewer.photo.path)
                        return;
                    const txt = App.copyLiveText(viewer.photo.path);
                    viewer.flashToast(txt !== "" ? ("Copied Text (" + txt.length + " chars)") : "No Text Found");
                }
            }
        }
    }

    EditPanel {
        id: editPanel
        visible: viewer.editing && !viewer.film && !viewer.animated && (viewer.photo.path ?? "") !== ""
        anchors.right: parent.right
        y: Look.toolbar
        height: parent.height - y
        photoPath: viewer.photo.path ?? ""
        comparing: viewer.comparing
        onCompareHeld: (held) => viewer.comparing = held
        onCloseRequested: viewer.editing = false
    }
}
