import QtQuick
import QtQuick.Window
import QtMultimedia
import Ambrosia
import Photos
import "photos.mjs" as Logic

// A slideshow (File ▸ Play Slideshow): the chosen pictures, or all of the
// row shown from the one chosen, each for a few seconds over the whole
// screen on black, one dissolving into the next while it drifts nearer or
// further (as a Mac's Ken Burns), round and round until Escape. Space
// holds it and lets it go, the arrows step, and the pointer, moved,
// brings a few controls up at the foot for a moment. The screen neither
// dims nor locks meanwhile. No music (a Mac plays some).
//
// Two leaves: one shows a picture, the other reads the next where it
// isn't seen and comes on over it when its turn has come.
Window {
    id: show

    required property var shelf
    // The pictures played, by path (null: all of the shelf's); the slide
    // shown; whether it is held.
    property var paths: null
    property int at: 0
    property bool paused: false
    readonly property int count: paths !== null ? paths.length : shelf.count
    // The leaf shown is `one` (else `two`); the slide the other holds, or
    // is reading (-1: none); whether that one is to come on as soon as it
    // can, and how fast; which way the show is going; how many in a row
    // couldn't be read.
    property bool first: false
    readonly property Image shownLeaf: first ? one : two
    readonly property Image nextLeaf: first ? two : one
    property int ready: -1
    property bool wanted: false
    property bool quick: false
    property int direction: 1
    property int missed: 0
    property bool wasActive: false
    // A picture stays this long, of which the transition at each end.
    property int hold: 4500
    property int fade: 1000
    property bool fitToMusic: false
    property string transitionStyle: "Dissolve"
    property string transitionDirection: "R" // "U" | "D" | "L" | "R"
    property bool kenBurns: true
    property string activeVideoPath: ""
    property string musicPath: ""
    readonly property int effectiveHold: {
        if (fitToMusic && musicPath !== "" && bgMusic && bgMusic.duration > 0 && count > 0)
            return Math.max(1000, Math.round(bgMusic.duration / count));
        return Math.max(500, hold);
    }
    readonly property var videoPlayer: slideVideo.item ? slideVideo.item.player : null
    readonly property var bgMusic: musicLoader.item ? musicLoader.item.player : null

    signal ended()

    width: Screen.width
    height: Screen.height
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "black"
    title: qsTr("Slideshow")
    visible: false

    function photoAt(slide) {
        return paths !== null ? shelf.get(shelf.rowOf(paths[slide])) : shelf.get(slide);
    }
    function play(chosen, from) {
        paths = chosen;
        if (count <= 0)
            return;
        at = Math.max(0, Math.min(count - 1, from));
        paused = false;
        stopTransitions();
        one.opacity = 0;
        two.opacity = 0;
        one.x = 0;
        two.x = 0;
        one.y = 0;
        two.y = 0;
        one.scale = 1;
        two.scale = 1;
        first = false;
        missed = 0;
        direction = 1;
        wasActive = false;
        controls = false;
        showFullScreen();
        requestActivate();
        keys.forceActiveFocus();
        App.stayAwake(true);
        prepare(at);
        quick = true;
        wanted = true;
        arrive();
        if (bgMusic && musicPath !== "")
            bgMusic.play();
    }
    function end() {
        if (!visible)
            return;
        wanted = false;
        ready = -1;
        activeVideoPath = "";
        if (bgMusic)
            bgMusic.stop();
        turn.stop();
        stopTransitions();
        App.stayAwake(false);
        visible = false;
        one.source = "";
        two.source = "";
        ended();
    }
    // The leaf not shown starts reading a slide.
    function prepare(slide) {
        const photo = photoAt(slide);
        ready = slide;
        nextLeaf.source = photo.key !== undefined ? "image://photo/0/" + photo.key : "";
    }
    // The leaf not shown has its picture, or can't have it: when its turn
    // has come it goes on over the other; one that can't be read is passed
    // over.
    function arrive() {
        if (!wanted || ready < 0 || !visible)
            return;
        const leaf = nextLeaf;
        if (leaf.status === Image.Loading)
            return;
        if (leaf.status !== Image.Ready) {
            if (++missed >= count)
                return end();
            prepare(Logic.slideAfter(ready, direction, count));
            Qt.callLater(arrive);
            return;
        }
        missed = 0;
        wanted = false;
        at = ready;
        ready = -1;
        const old = shownLeaf;
        first = !first;
        if (kenBurns)
            leaf.drift(at % 2 === 0);
        else
            leaf.resetScale();
        runTransition(leaf, old, quick ? 260 : fade);
        const cur = photoAt(at);
        if ((cur.duration ?? 0) > 0 && (cur.path ?? "") !== "") {
            turn.stop();
            activeVideoPath = cur.path;
        } else {
            activeVideoPath = "";
            if (!paused)
                turn.restart();
        }
    }
    function stopTransitions() {
        cross.stop();
        slideAnim.stop();
        pushAnim.stop();
        fadeAnim.stop();
    }
    function completeTransitions() {
        cross.complete();
        slideAnim.complete();
        pushAnim.complete();
        fadeAnim.complete();
    }
    function finishTransition() {
        if (show.visible && show.ready < 0) {
            show.direction = 1;
            show.prepare(Logic.slideAfter(show.at, 1, show.count));
        }
    }
    function runTransition(incoming, outgoing, dur) {
        stopTransitions();
        incoming.z = 2;
        outgoing.z = 1;
        const clampedDur = Math.max(120, Math.min(2500, dur));
        if (transitionStyle === "None") {
            incoming.x = 0;
            incoming.y = 0;
            outgoing.x = 0;
            outgoing.y = 0;
            incoming.opacity = 1;
            outgoing.opacity = 0;
            finishTransition();
            return;
        }
        const vertical = (transitionDirection === "U" || transitionDirection === "D");
        // macOS Photos direction names the motion direction:
        // "R" moves rightward (enters from -width), "L" moves leftward (enters from +width),
        // "D" moves downward (enters from -height), "U" moves upward (enters from +height).
        const enterSign = (transitionDirection === "R" || transitionDirection === "D") ? -1 : 1;
        const dir = (direction >= 0 ? 1 : -1) * enterSign;
        if (transitionStyle === "Slide") {
            outgoing.x = 0;
            outgoing.y = 0;
            incoming.x = vertical ? 0 : (dir * show.width);
            incoming.y = vertical ? (dir * show.height) : 0;
            incoming.opacity = 1;
            slideAnim.incoming = incoming;
            slideAnim.outgoing = outgoing;
            slideAnim.time = clampedDur;
            slideAnim.restart();
        } else if (transitionStyle === "Push") {
            outgoing.x = 0;
            outgoing.y = 0;
            incoming.x = vertical ? 0 : (dir * show.width);
            incoming.y = vertical ? (dir * show.height) : 0;
            incoming.opacity = 1;
            pushAnim.incoming = incoming;
            pushAnim.outgoing = outgoing;
            pushAnim.outToX = vertical ? 0 : (-dir * show.width);
            pushAnim.outToY = vertical ? (-dir * show.height) : 0;
            pushAnim.time = clampedDur;
            pushAnim.restart();
        } else if (transitionStyle === "Fade") {
            incoming.x = 0;
            incoming.y = 0;
            outgoing.x = 0;
            outgoing.y = 0;
            incoming.opacity = 0;
            fadeAnim.incoming = incoming;
            fadeAnim.outgoing = outgoing;
            fadeAnim.time = Math.max(120, Math.round(clampedDur / 2));
            fadeAnim.restart();
        } else {
            incoming.x = 0;
            incoming.y = 0;
            outgoing.x = 0;
            outgoing.y = 0;
            cross.incoming = incoming;
            cross.outgoing = outgoing;
            cross.time = clampedDur;
            cross.restart();
        }
    }
    function step(by) {
        if (count <= 0)
            return;
        // (A transition under way ends where it was going.)
        completeTransitions();
        direction = by;
        prepare(Logic.slideAfter(at, by, count));
        quick = true;
        wanted = true;
        arrive();
    }
    function togglePaused() {
        paused = !paused;
        if (paused) {
            turn.stop();
            if (videoPlayer)
                videoPlayer.pause();
            if (bgMusic)
                bgMusic.pause();
        } else {
            if (bgMusic && musicPath !== "")
                bgMusic.play();
            if (activeVideoPath !== "" && videoPlayer) {
                videoPlayer.play();
            } else {
                direction = 1;
                turn.restart();
            }
        }
    }

    onActiveChanged: {
        if (active)
            wasActive = true;
        else if (wasActive && visible)
            end();
    }
    onClosing: end()
    // The pictures changed under it: it goes on with those there are.
    onCountChanged: {
        if (!visible)
            return;
        if (count <= 0)
            end();
        else if (at >= count)
            at = count - 1;
    }

    ParallelAnimation {
        id: cross
        property Image incoming: null
        property Image outgoing: null
        property int time: show.fade
        NumberAnimation { target: cross.incoming; property: "opacity"; to: 1; duration: Theme.reduceMotion ? 0 : cross.time; easing.type: Easing.InOutQuad }
        NumberAnimation { target: cross.outgoing; property: "opacity"; to: 0; duration: Theme.reduceMotion ? 0 : cross.time; easing.type: Easing.InOutQuad }
        onFinished: show.finishTransition()
    }
    ParallelAnimation {
        id: slideAnim
        property Image incoming: null
        property Image outgoing: null
        property int time: show.fade
        NumberAnimation { target: slideAnim.incoming; property: "x"; to: 0; duration: Theme.reduceMotion ? 0 : slideAnim.time; easing.type: Easing.OutCubic }
        NumberAnimation { target: slideAnim.incoming; property: "y"; to: 0; duration: Theme.reduceMotion ? 0 : slideAnim.time; easing.type: Easing.OutCubic }
        NumberAnimation { target: slideAnim.outgoing; property: "opacity"; to: 0; duration: Theme.reduceMotion ? 0 : slideAnim.time; easing.type: Easing.OutCubic }
        onFinished: show.finishTransition()
    }
    ParallelAnimation {
        id: pushAnim
        property Image incoming: null
        property Image outgoing: null
        property real outToX: -show.width
        property real outToY: 0
        property int time: show.fade
        NumberAnimation { target: pushAnim.incoming; property: "x"; to: 0; duration: Theme.reduceMotion ? 0 : pushAnim.time; easing.type: Easing.InOutCubic }
        NumberAnimation { target: pushAnim.incoming; property: "y"; to: 0; duration: Theme.reduceMotion ? 0 : pushAnim.time; easing.type: Easing.InOutCubic }
        NumberAnimation { target: pushAnim.outgoing; property: "x"; to: pushAnim.outToX; duration: Theme.reduceMotion ? 0 : pushAnim.time; easing.type: Easing.InOutCubic }
        NumberAnimation { target: pushAnim.outgoing; property: "y"; to: pushAnim.outToY; duration: Theme.reduceMotion ? 0 : pushAnim.time; easing.type: Easing.InOutCubic }
        onFinished: {
            if (outgoing) {
                outgoing.opacity = 0;
                outgoing.x = 0;
                outgoing.y = 0;
            }
            show.finishTransition();
        }
    }
    SequentialAnimation {
        id: fadeAnim
        property Image incoming: null
        property Image outgoing: null
        property int time: 500
        NumberAnimation { target: fadeAnim.outgoing; property: "opacity"; to: 0; duration: Theme.reduceMotion ? 0 : fadeAnim.time; easing.type: Easing.InQuad }
        NumberAnimation { target: fadeAnim.incoming; property: "opacity"; to: 1; duration: Theme.reduceMotion ? 0 : fadeAnim.time; easing.type: Easing.OutQuad }
        onFinished: show.finishTransition()
    }
    Timer {
        id: turn
        interval: show.effectiveHold
        onTriggered: {
            show.quick = false;
            show.wanted = true;
            if (show.ready < 0)
                show.prepare(Logic.slideAfter(show.at, 1, show.count));
            show.arrive();
        }
    }

    component Leaf: Image {
        id: leaf
        width: show.width
        height: show.height
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(Math.ceil(show.width * Screen.devicePixelRatio), Math.ceil(show.height * Screen.devicePixelRatio))
        opacity: 0
        onStatusChanged: if (show.nextLeaf === leaf) show.arrive()
        // Nearer, or from near to as it is, for as long as it is seen.
        function drift(nearer) {
            if (Theme.reduceMotion || !show.kenBurns) {
                drifting.stop();
                scale = 1;
                return;
            }
            drifting.from = nearer ? 1 : 1.07;
            drifting.to = nearer ? 1.07 : 1;
            drifting.restart();
        }
        function resetScale() {
            drifting.stop();
            scale = 1;
        }
        NumberAnimation {
            id: drifting
            target: leaf
            property: "scale"
            duration: show.hold + 2 * show.fade
            paused: running && show.paused
        }
    }
    Leaf { id: one }
    Leaf { id: two }

    // Plays videos natively during the slideshow and advances when the clip ends.
    Loader {
        id: slideVideo
        anchors.fill: parent
        z: 3
        active: show.visible && show.activeVideoPath !== ""
        sourceComponent: Item {
            property alias player: mp
            MediaPlayer {
                id: mp
                source: show.activeVideoPath !== "" ? Library.addresses([show.activeVideoPath])[0] : ""
                videoOutput: vo
                audioOutput: AudioOutput {}
                onSourceChanged: if (source.toString() !== "" && !show.paused) play()
                onMediaStatusChanged: {
                    if (mediaStatus === MediaPlayer.EndOfMedia && show.visible && !show.paused) {
                        show.activeVideoPath = "";
                        show.step(1);
                    }
                }
                Component.onCompleted: if (source.toString() !== "" && !show.paused) play()
            }
            VideoOutput {
                id: vo
                anchors.fill: parent
                visible: mp.playbackState !== MediaPlayer.StoppedState || mp.position > 0
            }
        }
    }

    // Looping slideshow background music (automatically muted while a video slide plays).
    Loader {
        id: musicLoader
        active: show.visible && show.musicPath !== ""
        sourceComponent: Item {
            property alias player: bgm
            MediaPlayer {
                id: bgm
                source: show.musicPath !== "" ? Library.addresses([show.musicPath])[0] : ""
                loops: MediaPlayer.Infinite
                audioOutput: AudioOutput {
                    volume: 0.65
                    muted: show.activeVideoPath !== ""
                }
                onSourceChanged: if (source.toString() !== "" && show.visible && !show.paused) play()
                Component.onCompleted: if (source.toString() !== "" && show.visible && !show.paused) play()
            }
        }
    }

    Connections {
        target: App
        function onMusicChosen(path) {
            show.musicPath = path;
            if (show.visible && !show.paused && show.bgMusic)
                show.bgMusic.play();
        }
    }

    Item {
        id: keys
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        focus: true
        Keys.onPressed: (event) => {
            switch (event.key) {
            case Qt.Key_Escape: show.end(); break;
            case Qt.Key_Space: show.togglePaused(); break;
            case Qt.Key_Left: show.step(-1); break;
            case Qt.Key_Right: show.step(1); break;
            case Qt.Key_T: show.transitionStyle = Logic.nextChoice(Logic.slideshowTransitions, show.transitionStyle); show.controls = true; rest.restart(); break;
            case Qt.Key_K: show.kenBurns = !show.kenBurns; show.controls = true; rest.restart(); break;
            case Qt.Key_M: App.chooseMusicFile(); show.controls = true; rest.restart(); break;
            default: return;
            }
            event.accepted = true;
        }
    }
    Shortcut {
        sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]
        onActivated: show.end()
    }

    // The pointer is not seen until it moves; then the controls come up,
    // and go again when it has rested.
    property bool controls: false
    property point seen: Qt.point(-1, -1)
    Timer {
        id: rest
        interval: 2500
        onTriggered: {
            if (over.hovered)
                restart();
            else
                show.controls = false;
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        cursorShape: show.controls ? Qt.ArrowCursor : Qt.BlankCursor
        onPositionChanged: (mouse) => {
            const moved = show.seen.x >= 0 && (Math.abs(mouse.x - show.seen.x) > 2 || Math.abs(mouse.y - show.seen.y) > 2);
            show.seen = Qt.point(mouse.x, mouse.y);
            if (moved) {
                show.controls = true;
                rest.restart();
            }
        }
    }
    Rectangle {
        id: hud
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 56
        width: buttons.width + 16
        height: 48
        radius: 24
        color: "#b8242424"
        border.width: 1
        border.color: "#24ffffff"
        opacity: show.controls ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200 } }
        HoverHandler { id: over }

        Row {
            id: buttons
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: [
                    { glyph: "chevronLeft", name: "Previous", run: () => show.step(-1) },
                    { glyph: show.paused ? "play" : "pause", name: show.paused ? "Play" : "Pause", run: () => show.togglePaused() },
                    { glyph: "chevronRight", name: "Next", run: () => show.step(1) },
                ]
                Item {
                    id: button
                    required property var modelData
                    width: 42
                    height: 40
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name
                    Rectangle {
                        anchors.centerIn: parent
                        width: 34
                        height: 34
                        radius: 17
                        color: press.pressed ? "#33ffffff" : press.containsMouse ? "#1affffff" : "transparent"
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: button.modelData.glyph
                        size: 20
                        color: "white"
                    }
                    MouseArea {
                        id: press
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            button.modelData.run();
                            keys.forceActiveFocus();
                        }
                    }
                }
            }
            Rectangle { width: 1; height: 22; anchors.verticalCenter: parent.verticalCenter; color: "#28ffffff" }
            // Transition style pill (Dissolve / Slide / Push / Fade)
            Item {
                width: transLbl.implicitWidth + 22
                height: 40
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: transMa.pressed ? "#33ffffff" : transMa.containsMouse ? "#1effffff" : "#12ffffff"
                    Text {
                        id: transLbl
                        anchors.centerIn: parent
                        text: show.transitionStyle
                        color: "white"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.weight: 500
                        renderType: Text.NativeRendering
                    }
                }
                MouseArea {
                    id: transMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        show.transitionStyle = Logic.nextChoice(Logic.slideshowTransitions, show.transitionStyle);
                        rest.restart();
                        keys.forceActiveFocus();
                    }
                }
            }
            // Speed pill (3s / 4.5s / 7s)
            Item {
                width: speedLbl.implicitWidth + 20
                height: 40
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: speedMa.pressed ? "#33ffffff" : speedMa.containsMouse ? "#1effffff" : "#12ffffff"
                    Text {
                        id: speedLbl
                        anchors.centerIn: parent
                        text: (show.hold / 1000) + "s"
                        color: "white"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.weight: 500
                        renderType: Text.NativeRendering
                    }
                }
                MouseArea {
                    id: speedMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        show.hold = Logic.nextChoice(Logic.slideshowSpeeds, show.hold);
                        rest.restart();
                        keys.forceActiveFocus();
                    }
                }
            }
            // Ken Burns toggle pill
            Item {
                width: kbLbl.implicitWidth + 20
                height: 40
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: show.kenBurns ? "#44ffffff" : (kbMa.containsMouse ? "#1effffff" : "#12ffffff")
                    Text {
                        id: kbLbl
                        anchors.centerIn: parent
                        text: qsTr("Ken Burns")
                        color: show.kenBurns ? "white" : "#99ffffff"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.weight: 500
                        renderType: Text.NativeRendering
                    }
                }
                MouseArea {
                    id: kbMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        show.kenBurns = !show.kenBurns;
                        rest.restart();
                        keys.forceActiveFocus();
                    }
                }
            }
            // Background music picker pill (click to choose track; right-click to clear)
            Item {
                width: musicLbl.implicitWidth + 20
                height: 40
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 28
                    radius: 14
                    color: show.musicPath !== "" ? "#44ffffff" : (musicMa.containsMouse ? "#1effffff" : "#12ffffff")
                    Text {
                        id: musicLbl
                        anchors.centerIn: parent
                        text: Logic.slideshowMusicLabel(show.musicPath)
                        color: show.musicPath !== "" ? "white" : "#99ffffff"
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.weight: 500
                        renderType: Text.NativeRendering
                    }
                }
                MouseArea {
                    id: musicMa
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton && show.musicPath !== "") {
                            show.musicPath = "";
                        } else {
                            App.chooseMusicFile();
                        }
                        rest.restart();
                        keys.forceActiveFocus();
                    }
                }
            }
            // Slide counter
            Text {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: 6
                rightPadding: 6
                text: (show.at + 1) + " / " + Math.max(1, show.count)
                color: "#b8ffffff"
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }
            Rectangle { width: 1; height: 22; anchors.verticalCenter: parent.verticalCenter; color: "#28ffffff" }
            // Close button
            Item {
                width: 42
                height: 40
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Close")
                Rectangle {
                    anchors.centerIn: parent
                    width: 34
                    height: 34
                    radius: 17
                    color: closeMa.pressed ? "#33ffffff" : closeMa.containsMouse ? "#1affffff" : "transparent"
                }
                Glyph {
                    anchors.centerIn: parent
                    name: "close"
                    size: 20
                    color: "white"
                }
                MouseArea {
                    id: closeMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: show.end()
                }
            }
        }
    }
}
