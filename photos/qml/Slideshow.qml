import QtQuick
import QtQuick.Window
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
    // A picture stays this long, of which the dissolve at each end.
    readonly property int hold: 4500
    readonly property int fade: 1000

    signal ended()

    width: Screen.width
    height: Screen.height
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "black"
    title: "Slideshow"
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
        cross.stop();
        one.opacity = 0;
        two.opacity = 0;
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
    }
    function end() {
        if (!visible)
            return;
        wanted = false;
        ready = -1;
        turn.stop();
        cross.stop();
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
        leaf.drift(at % 2 === 0);
        cross.incoming = leaf;
        cross.outgoing = old;
        cross.time = quick ? 260 : fade;
        cross.restart();
        if (!paused)
            turn.restart();
    }
    function step(by) {
        if (count <= 0)
            return;
        // (A dissolve under way ends where it was going.)
        cross.complete();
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
        } else {
            direction = 1;
            turn.restart();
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
        NumberAnimation { target: cross.incoming; property: "opacity"; to: 1; duration: cross.time; easing.type: Easing.InOutQuad }
        NumberAnimation { target: cross.outgoing; property: "opacity"; to: 0; duration: cross.time; easing.type: Easing.InOutQuad }
        // The one that went reads what comes next.
        onFinished: {
            if (show.visible && show.ready < 0) {
                show.direction = 1;
                show.prepare(Logic.slideAfter(show.at, 1, show.count));
            }
        }
    }
    Timer {
        id: turn
        interval: show.hold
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
            drifting.from = nearer ? 1 : 1.07;
            drifting.to = nearer ? 1.07 : 1;
            drifting.restart();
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

    Item {
        id: keys
        focus: true
        Keys.onPressed: (event) => {
            switch (event.key) {
            case Qt.Key_Escape: show.end(); break;
            case Qt.Key_Space: show.togglePaused(); break;
            case Qt.Key_Left: show.step(-1); break;
            case Qt.Key_Right: show.step(1); break;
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
        Behavior on opacity { NumberAnimation { duration: 200 } }
        HoverHandler { id: over }

        Row {
            id: buttons
            anchors.centerIn: parent
            Repeater {
                model: [
                    { glyph: "chevronLeft", name: "Previous", run: () => show.step(-1) },
                    { glyph: show.paused ? "play" : "pause", name: show.paused ? "Play" : "Pause", run: () => show.togglePaused() },
                    { glyph: "chevronRight", name: "Next", run: () => show.step(1) },
                    { glyph: "close", name: "Close", run: () => show.end() },
                ]
                Item {
                    id: button
                    required property var modelData
                    width: 46
                    height: 40
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name
                    Rectangle {
                        anchors.centerIn: parent
                        width: 36
                        height: 36
                        radius: 18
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
        }
    }
}
