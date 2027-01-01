import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import Qt.labs.platform as Platform
import QtMultimedia
import Ambrosia
import Files

// Quick Look (Space, ⌘Y): the item selected, in a dark panel over its
// window. A picture shows as itself at one point a pixel (smaller if the
// screen is), text as text, a document of words (rich text, a Word or
// OpenDocument text) whole, to scroll through, a sheet or slides as the
// first page, anything else as its icon beside its name, size and date. It follows the window's selection: the arrows move it, Space,
// Esc or ⌘Y close it. Placed on Finder's measurements, in points.
Window {
    id: look
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var finder
    readonly property var shown: finder.shownInfo

    readonly property int bar: 38 // the title bar
    readonly property bool picture: info.preview === "image"
    readonly property bool video: info.preview === "video"
    readonly property bool audio: info.preview === "audio"
    readonly property bool media: video || audio
    readonly property color toolInk: Finder.lookControl
    function formatMediaMs(ms) {
        const s = Math.max(0, Math.floor((Number(ms) || 0) / 1000));
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const r = s % 60;
        const pad = (n) => (n < 10 ? "0" : "") + n;
        return h > 0 ? (h + ":" + pad(m) + ":" + pad(r)) : (m + ":" + pad(r));
    }
    readonly property bool text: info.preview === "text"
    // A document of words, read whole (flow): a Mac shows rich text and an
    // OpenDocument text in a text view on the panel's page, a Word document
    // on a white sheet.
    readonly property bool flowed: info.preview === "page" && flow.ready
    // Another office document's first page, once it is drawn (until then,
    // and if it can't be, the small panel); a document of words that
    // couldn't be read whole, too.
    readonly property bool firstPage: info.preview === "page" && !flow.ready && !flow.loading && sheet.status === Image.Ready && sheet.implicitWidth > 1
    readonly property bool full: visibility === Window.FullScreen
    // In full screen, whether the pointer moved a moment ago: the bar shows.
    property bool awake: true
    property bool playingShow: false
    property real imageZoom: 1.0
    onFullChanged: {
        awake = true;
        if (!full)
            playingShow = false;
        doze.restart();
    }
    Timer {
        id: slideTimer
        running: look.full && look.playingShow
        interval: 4000
        repeat: true
        onTriggered: {
            if (look.finder.folder.count <= 1) {
                look.playingShow = false;
                return;
            }
            const next = look.finder.current + 1;
            if (next >= look.finder.folder.count)
                look.finder.select(0, false, false);
            else
                look.finder.stepItem(1);
        }
    }
    // The panel's size for what it shows: a picture with a 5-point frame
    // beside and below it, fitted to the screen; text in Finder's page;
    // anything else in the small panel.
    readonly property size wanted: {
        if (picture) {
            const p = info.pictureSize;
            const pw = Math.max(1, p.width), ph = Math.max(1, p.height);
            const k = Math.min(1, (Screen.desktopAvailableWidth * 0.85 - 10) / pw,
                               (Screen.desktopAvailableHeight * 0.85 - bar - 5) / ph);
            return Qt.size(Math.round(pw * k) + 10, Math.round(ph * k) + bar + 5);
        }
        if (video)
            return Qt.size(Math.min(760, Math.round(Screen.desktopAvailableWidth * 0.80)),
                           Math.min(480, Math.round(Screen.desktopAvailableHeight * 0.78)));
        if (audio)
            return Qt.size(576, 328);
        if (text)
            return Qt.size(816, Math.min(849, Math.round(Screen.desktopAvailableHeight * 0.9)));
        if (flowed)
            return Qt.size(Math.round(flow.wide) + 10, Math.round(Math.min(flow.pageTall, Screen.desktopAvailableHeight * 0.85 - bar - 5)) + bar + 5);
        if (firstPage) {
            // The page as tall as the screen takes, to a point a pixel.
            const dpr = Math.max(0.5, Screen.devicePixelRatio || 1);
            const sh = Math.max(1, sheet.implicitHeight);
            const tall = Math.min(sh / dpr, Screen.desktopAvailableHeight * 0.85 - bar - 5);
            return Qt.size(Math.round(tall * Math.max(1, sheet.implicitWidth) / sh) + 10, Math.round(tall) + bar + 5);
        }
        return Qt.size(576, 328);
    }

    // (A document's page comes a moment after it is asked for: the panel
    // keeps its size meanwhile, and first shows once the page is there. A
    // size that changed just as the window appeared lost to the size the
    // compositor had been told.)
    readonly property bool waiting: info.preview === "page" && info.thumb !== "" && !flow.ready
                                    && (flow.loading || sheet.status === Image.Loading || sheet.status === Image.Null)
    property size natural: Qt.size(576, 328)
    property bool opened: false
    function settle() {
        if (waiting)
            return;
        natural = wanted;
        opened = true;
    }
    onWantedChanged: settle()
    onWaitingChanged: settle()

    width: natural.width
    height: natural.height
    visible: opened
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: info.title

    ItemInfo {
        id: info
        url: look.shown.url ?? ""
        onUrlChanged: look.imageZoom = 1.0
    }
    DocumentFlow {
        id: flow
        thumb: info.preview === "page" ? info.thumb : ""
        // (Measured: a Mac's text view shows them white in Dark.)
        ink: Finder.dark ? "#ffffff" : "#000000"
    }

    // Space, Esc, ⌘W, ⌘. and ⌘Y close it; ⌥⌘Y toggles Full Screen; ⌘+/⌘-/⌘0 zoom images;
    // ⌘C / ⌘A copy & select text in Quick Look; every other key is the window's.
    function keyPressed(event) {
        const ctrl = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        const alt = (event.modifiers & Qt.AltModifier) !== 0;
        if (ctrl && alt && event.key === Qt.Key_Y) {
            event.accepted = true;
            if (full) showNormal(); else showFullScreen();
            return;
        }
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Escape
                || (ctrl && (event.key === Qt.Key_Y || event.key === Qt.Key_W || event.key === Qt.Key_Period))) {
            event.accepted = true;
            if (full)
                showNormal();
            else
                finder.closeLook();
            return;
        }
        if (look.media && (event.key === Qt.Key_K || (alt && event.key === Qt.Key_Space))) {
            if (qlPlayer.playbackState === MediaPlayer.PlayingState) qlPlayer.pause();
            else qlPlayer.play();
            event.accepted = true;
            return;
        }
        if (ctrl && look.picture) {
            if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) {
                imageZoom = Math.min(4.0, imageZoom * 1.25);
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_Minus) {
                imageZoom = Math.max(1.0, imageZoom / 1.25);
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_0) {
                imageZoom = 1.0;
                event.accepted = true;
                return;
            }
        }
        if (ctrl && event.key === Qt.Key_C) {
            if (look.text) {
                if (page.selectedText === "")
                    page.selectAll();
                page.copy();
                event.accepted = true;
                return;
            }
            if (look.flowed) {
                flow.copyAll();
                event.accepted = true;
                return;
            }
            if (info.url.toString() !== "") {
                FileOps.copyToClipboard([info.url]);
                event.accepted = true;
                return;
            }
        }
        if (ctrl && event.key === Qt.Key_A && look.text) {
            page.selectAll();
            event.accepted = true;
            return;
        }
        finder.keyPressed(event);
    }

    onVisibleChanged: if (visible) App.decorate(look, Finder.lookRadius)
    Component.onCompleted: settle()

    Rectangle {
        id: panel
        anchors.fill: parent
        radius: look.full ? 0 : Finder.lookRadius
        // Full screen is Finder's: black, and the bar away until the
        // pointer moves (and the pointer with it).
        color: look.full ? "black" : Finder.lookFill
        border.width: look.full ? 0 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.32))
            : Finder.lookRim
        focus: true
        Keys.onPressed: (event) => look.keyPressed(event)

        HoverHandler {
            cursorShape: look.full && !look.awake ? Qt.BlankCursor : Qt.ArrowCursor
            // Only a pointer that has moved: Qt sends a hover again at
            // the same place whenever the window redraws (the bar fading
            // out would wake it).
            property point last
            onPointChanged: {
                const at = point.scenePosition;
                if (at.x === last.x && at.y === last.y)
                    return;
                last = at;
                look.awake = true;
                doze.restart();
            }
        }
        Timer {
            id: doze
            interval: 2000
            onTriggered: look.awake = false
        }

        DragHandler {
            target: null
            onActiveChanged: if (active) look.startSystemMove()
        }

        // The bar's things: in full screen on a dark strip over what is
        // shown, there while the pointer is awake.
        Item {
        id: chrome
        anchors.fill: parent
        z: 1
        opacity: !look.full || look.awake ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            NumberAnimation { duration: Theme.reduceMotion ? 0 : 200 }
        }
        Rectangle {
            visible: look.full
            width: parent.width
            height: look.bar
            color: "#b3000000"
        }

        // Close and full screen: filled circles, their glyphs cut out.
        Repeater {
            model: [
                { x: 18, name: qsTr("Close Quick Look"), stroke: "M3.9 3.9l4.2 4.2M8.1 3.9l-4.2 4.2", fill: "", act: () => look.finder.closeLook() },
                { x: 38, name: look.full ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen"), stroke: "", fill: "M3.3 3.3h4L3.3 7.3zM8.7 8.7h-4l4-4z",
                  act: () => look.full ? look.showNormal() : look.showFullScreen() },
            ]
            Rectangle {
                id: circle
                required property var modelData
                anchors.left: parent.left
                anchors.leftMargin: modelData.x - 6
                y: look.bar / 2 - 6
                width: 12
                height: 12
                radius: 6
                color: look.full ? "#9a9a9a" : Finder.lookControl
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: circle.modelData.stroke ? (look.full ? "black" : Finder.lookFill) : "transparent"
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathSvg { path: circle.modelData.stroke }
                    }
                    ShapePath {
                        strokeColor: "transparent"
                        fillColor: circle.modelData.fill ? (look.full ? "black" : Finder.lookFill) : "transparent"
                        PathSvg { path: circle.modelData.fill }
                    }
                }
                TapHandler { onTapped: circle.modelData.act() }
            }
        }

        // The name, beside the circles, over a picture or text.
        Label {
            visible: look.picture || look.text || look.flowed
            anchors.left: parent.left
            anchors.leftMargin: 52.5
            anchors.right: shareButton.left
            anchors.rightMargin: (look.picture && !look.full ? 92 : 0) + 12
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: look.bar / 2 - 0.5
            horizontalAlignment: Text.AlignLeft
            font.pixelSize: 13
            font.weight: 700
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            text: info.title
            elide: Text.ElideMiddle
            color: look.full ? "#e6e6e6" : Finder.lookTitle
        }

        // Share action beside "Open with …" (or right-aligned on folders), matching macOS 26 Quick Look.
        Item {
            id: shareButton
            anchors.right: openButton.visible ? openButton.left : parent.right
            anchors.rightMargin: openButton.visible ? 11.5 : 12
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: look.bar / 2 - 0.25
            width: 24
            height: 24
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Share")
            Glyph {
                anchors.centerIn: parent
                name: "share"
                size: 17
                // Grey as a Mac's (#9c9c9c Dark / #7e7e7e Light), full ink under the pointer.
                color: look.full ? "#e6e6e6" : shareHover.hovered ? Theme.color.label.primary : look.toolInk
            }
            HoverHandler { id: shareHover }
            TapHandler {
                onTapped: {
                    const ways = App.shareWays([info.url]);
                    if (ways && ways.length > 0)
                        App.share(ways[0].id);
                }
            }
        }

        // Once Rotate Left has written the picture: its size and itself again.
        Timer {
            id: turned
            interval: 400
            onTriggered: {
                info.refresh();
                shown.source = "";
                shown.source = Qt.binding(() => look.picture ? info.fileUrl : "");
            }
        }
        // A picture's Rotate and Markup, left of Share as a Mac's: their
        // centers 38.75 and 80.25 points left of Share's. PDF Markup is not
        // offered because Preview's Markup toolbar only edits raster images.
        Repeater {
            model: !look.full && look.picture ? [
                { glyph: "rotateLeft", from: 38.75, dy: 0, act: () => {
                    look.finder.rotateLeft([info.url]);
                    turned.restart();
                } },
                { glyph: "markup", from: 80.25, dy: 0, act: () => {
                    App.markup(info.url);
                    look.finder.closeLook();
                } }
            ] : []
            Item {
                id: tool
                required property var modelData
                anchors.right: shareButton.horizontalCenter
                anchors.rightMargin: modelData.from - width / 2
                anchors.verticalCenter: parent.top
                anchors.verticalCenterOffset: look.bar / 2 + modelData.dy
                width: 24
                height: 24
                Glyph {
                    anchors.centerIn: parent
                    name: tool.modelData.glyph
                    size: 17
                    color: toolHover.hovered ? Theme.color.label.primary : look.toolInk
                }
                HoverHandler { id: toolHover }
                TapHandler { onTapped: tool.modelData.act() }
            }
        }

        // Full-screen floating bottom controls HUD strip (Prev, Play/Pause, Next,
        // Rotate/Markup for images, Exit Full Screen), matching macOS Finder Quick Look.
        Rectangle {
            visible: look.full
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 28
            width: fsControls.implicitWidth + 28
            height: 44
            radius: 22
            color: "#cc1c1c1e"
            border.width: 1
            border.color: "#38ffffff"

            Row {
                id: fsControls
                anchors.centerIn: parent
                spacing: 14

                Item {
                    width: 28; height: 28
                    Label {
                        anchors.centerIn: parent
                        text: look.LayoutMirroring.enabled ? "›" : "‹"
                        font.pixelSize: 22
                        font.weight: 500
                        color: "#f2f2f2"
                    }
                    TapHandler { onTapped: look.finder.stepItem(-1) }
                }
                Item {
                    width: 28; height: 28
                    Label {
                        anchors.centerIn: parent
                        text: look.playingShow ? "❚❚" : "▶"
                        font.pixelSize: look.playingShow ? 12 : 14
                        color: "#f2f2f2"
                    }
                    TapHandler { onTapped: look.playingShow = !look.playingShow }
                }
                Item {
                    width: 28; height: 28
                    Label {
                        anchors.centerIn: parent
                        text: look.LayoutMirroring.enabled ? "‹" : "›"
                        font.pixelSize: 22
                        font.weight: 500
                        color: "#f2f2f2"
                    }
                    TapHandler { onTapped: look.finder.stepItem(1) }
                }
                Rectangle {
                    width: 1; height: 18
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#38ffffff"
                }
                Item {
                    visible: look.picture
                    width: 28; height: 28
                    Glyph {
                        anchors.centerIn: parent
                        name: "rotateLeft"
                        size: 16
                        color: "#f2f2f2"
                    }
                    TapHandler {
                        onTapped: {
                            look.finder.rotateLeft([info.url]);
                            turned.restart();
                        }
                    }
                }
                Item {
                    visible: look.picture
                    width: 28; height: 28
                    Glyph {
                        anchors.centerIn: parent
                        name: "markup"
                        size: 16
                        color: "#f2f2f2"
                    }
                    TapHandler {
                        onTapped: {
                            App.markup(info.url);
                            look.finder.closeLook();
                        }
                    }
                }
                Item {
                    width: 28; height: 28
                    Label {
                        anchors.centerIn: parent
                        text: "⤢"
                        font.pixelSize: 16
                        color: "#f2f2f2"
                    }
                    TapHandler { onTapped: look.showNormal() }
                }
            }
        }

        // "Open with Preview": the app that opens it, as Finder names it.
        Rectangle {
            id: openButton
            visible: !info.isDir && info.appName !== ""
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: look.bar / 2
            width: Math.round(openText.implicitWidth) + 24
            height: 24
            radius: height / 2
            color: Finder.lookButton
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.24)
            Accessible.role: Accessible.Button
            Accessible.name: openText.text
            Label {
                id: openText
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                text: qsTr("Open with %1").arg(info.appName)
                color: Finder.lookButtonText
            }
            TapHandler {
                onTapped: {
                    App.openFile(info.url);
                    look.finder.closeLook();
                }
            }
        }

        }

        // A picture, as itself: in full screen, as large as the screen takes.
        // Clipped to concentric macOS 26 inner rounded corners (lookInnerRadius = 16pt).
        Item {
            id: pictureFrame
            visible: look.picture
            x: look.full ? 0 : 5
            y: look.full ? 0 : look.bar
            width: look.full ? parent.width : parent.width - 10
            height: look.full ? parent.height : parent.height - look.bar - 5
            layer.enabled: !look.full
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: pictureMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            // A PDF's page is paper: white under what it leaves bare (Qt draws
            // the page alone, see-through where nothing is printed).
            Rectangle {
                visible: look.picture && shown.status === Image.Ready && /\.pdf$/i.test(info.name)
                x: (parent.width - shown.paintedWidth) / 2
                y: (parent.height - shown.paintedHeight) / 2
                width: shown.paintedWidth
                height: shown.paintedHeight
                color: "#ffffff"
            }
            Image {
                id: shown
                anchors.fill: parent
                source: look.picture ? info.fileUrl : ""
                cache: false
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
                smooth: true
                mipmap: true
                scale: look.imageZoom
                Behavior on scale { NumberAnimation { duration: Theme.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic } }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                onDoubleClicked: look.imageZoom = look.imageZoom > 1.05 ? 1.0 : 2.0
                onWheel: wheel => {
                    if (!(wheel.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                        wheel.accepted = false;
                        return;
                    }
                    const dy = wheel.angleDelta.y;
                    if (dy > 0) look.imageZoom = Math.min(4.0, look.imageZoom * 1.15);
                    else if (dy < 0) look.imageZoom = Math.max(1.0, look.imageZoom / 1.15);
                    wheel.accepted = true;
                }
            }
            // macOS 27 Quick Look Copy Subject & Live Text (OCR) pill buttons appear on hover/feedback
            HoverHandler { id: qlImageHover }
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: qlContextMenu.open()
            }
            Row {
                visible: look.picture && shown.status === Image.Ready && !/\.pdf$/i.test(info.name)
                    && (qlImageHover.hovered || qlSubjectPill.feedback !== "" || qlLiveTextPill.feedback !== "")
                anchors { right: parent.right; bottom: parent.bottom; margins: 12 }
                spacing: 8

                Rectangle {
                    id: qlSubjectPill
                    property string feedback: ""
                    Timer {
                        id: qlSubjectReset
                        interval: 2400
                        onTriggered: qlSubjectPill.feedback = ""
                    }
                    width: qlSubLbl.implicitWidth + 20
                    height: 28
                    radius: 14
                    color: qlSubMa.containsMouse ? "#e8222226" : "#cc161618"
                    border.width: 0.5
                    border.color: Qt.rgba(1, 1, 1, 0.24)
                    Label {
                        id: qlSubLbl
                        anchors.centerIn: parent
                        text: qlSubjectPill.feedback !== "" ? qlSubjectPill.feedback : qsTr("Copy Subject")
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: qlSubMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const ok = FileOps.copySubject(info.url);
                            qlSubjectPill.feedback = ok ? qsTr("Copied Subject") : qsTr("Subject Failed");
                            qlSubjectReset.restart();
                        }
                    }
                }

                Rectangle {
                    id: qlLiveTextPill
                    property string feedback: ""
                    Timer {
                        id: qlLiveTextReset
                        interval: 2400
                        onTriggered: qlLiveTextPill.feedback = ""
                    }
                    width: qlLtLbl.implicitWidth + 20
                    height: 28
                    radius: 14
                    color: qlLtMa.containsMouse ? "#e8222226" : "#cc161618"
                    border.width: 0.5
                    border.color: Qt.rgba(1, 1, 1, 0.24)
                    Label {
                        id: qlLtLbl
                        anchors.centerIn: parent
                        text: qlLiveTextPill.feedback !== "" ? qlLiveTextPill.feedback : qsTr("Live Text")
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: "#ffffff"
                    }
                    MouseArea {
                        id: qlLtMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const extracted = FileOps.copyLiveText(info.url);
                            qlLiveTextPill.feedback = extracted !== "" ? qsTr("Copied Live Text") : qsTr("No Text Found");
                            qlLiveTextReset.restart();
                        }
                    }
                }
            }
        }
        Platform.Menu {
            id: qlContextMenu
            readonly property bool isRaster: look.picture && !/\.pdf$/i.test(info.name)
            readonly property bool isPdf: /\.pdf$/i.test(info.name)
            onAboutToShow: look.finder.menusOpen += 1
            onAboutToHide: look.finder.menusOpen = Math.max(0, look.finder.menusOpen - 1)
            Platform.MenuItem {
                visible: !info.isDir
                text: info.appName !== "" ? qsTr("Open with %1").arg(String(info.appName).replace(/&/g, "&&")) : qsTr("Open")
                onTriggered: {
                    App.openFile(info.url);
                    look.finder.closeLook();
                }
            }
            Platform.MenuSeparator { visible: !info.isDir }
            Platform.MenuItem {
                text: qsTr("Copy")
                enabled: info.url.toString() !== ""
                onTriggered: FileOps.copyToClipboard([info.url])
            }
            Platform.MenuItem {
                text: qsTr("Copy Pathname")
                enabled: info.url.toString() !== ""
                onTriggered: FileOps.copyPathnames([info.url])
            }
            Platform.MenuItem {
                visible: qlContextMenu.isRaster
                text: qsTr("Copy Subject")
                onTriggered: {
                    const ok = FileOps.copySubject(info.url);
                    qlSubjectPill.feedback = ok ? qsTr("Copied Subject") : qsTr("Subject Failed");
                    qlSubjectReset.restart();
                }
            }
            Platform.MenuItem {
                visible: qlContextMenu.isRaster
                text: qsTr("Copy Live Text")
                onTriggered: {
                    const extracted = FileOps.copyLiveText(info.url);
                    qlLiveTextPill.feedback = extracted !== "" ? qsTr("Copied Live Text") : qsTr("No Text Found");
                    qlLiveTextReset.restart();
                }
            }
            Platform.MenuSeparator { visible: look.picture }
            Platform.MenuItem {
                visible: look.picture
                text: qsTr("Rotate Left")
                onTriggered: {
                    look.finder.rotateLeft([info.url]);
                    turned.restart();
                }
            }
            Platform.MenuItem {
                visible: look.picture
                text: qsTr("Markup")
                onTriggered: {
                    App.markup(info.url);
                    look.finder.closeLook();
                }
            }
            Platform.MenuItem {
                visible: qlContextMenu.isRaster
                text: qsTr("Remove Background")
                onTriggered: FileOps.removeBackground([info.url])
            }
            Platform.MenuItem {
                visible: qlContextMenu.isRaster
                text: qsTr("Set Desktop Picture")
                onTriggered: App.setDesktopPicture(info.url)
            }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: look.full ? qsTr("Exit Full Screen") : qsTr("Enter Full Screen")
                onTriggered: look.full ? look.showNormal() : look.showFullScreen()
            }
            Platform.MenuItem {
                text: qsTr("Move to Trash")
                enabled: info.url.toString() !== ""
                onTriggered: FileOps.trash([info.url])
            }
        }
        Rectangle {
            id: pictureMask
            visible: false
            width: pictureFrame.width
            height: pictureFrame.height
            radius: look.full ? 0 : Finder.lookInnerRadius
            layer.enabled: true
        }

        // An office document's first page, as its thumbnail draws it.
        Image {
            id: sheet
            visible: look.firstPage
            x: look.full ? 0 : 5
            y: look.full ? 0 : look.bar
            width: look.full ? parent.width : parent.width - 10
            height: look.full ? parent.height : parent.height - look.bar - 5
            source: info.preview === "page" && !flow.ready && !flow.loading ? info.thumb : ""
            asynchronous: true
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(1024, 1024)
            smooth: true
            mipmap: true
            layer.enabled: !look.full
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: pictureMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }

        // A document of words, whole: strips of it down a list, on the
        // page (a Word document's sheet is white whatever the appearance).
        // In full screen, the page in the middle.
        Rectangle {
            visible: look.flowed
            x: look.full ? Math.round((parent.width - width) / 2) : 5
            y: look.bar
            width: look.full ? Math.min(Math.round(flow.wide), parent.width - 10) : parent.width - 10
            height: parent.height - look.bar - 5
            radius: look.full ? 0 : Finder.lookInnerRadius
            color: flow.sheet ? "#ffffff" : Finder.lookPage
            ListView {
                id: strips
                anchors.fill: parent
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: look.flowed ? flow.strips : 0
                cacheBuffer: flow.stripTall
                delegate: Image {
                    required property int index
                    width: flow.wide
                    height: Math.min(flow.stripTall, flow.tall - index * flow.stripTall)
                    source: flow.source + "/" + index
                    sourceSize.width: Math.ceil(flow.wide * Screen.devicePixelRatio)
                    asynchronous: true
                    cache: false // (a strip scrolled away isn't kept)
                }
                // (Another document of as many strips keeps the list's rows.)
                Connections {
                    target: flow
                    function onChanged() {
                        strips.contentY = 0;
                    }
                }
                Controls.ScrollBar.vertical: Controls.ScrollBar {
                    policy: Controls.ScrollBar.AsNeeded
                    contentItem: Rectangle {
                        implicitWidth: Theme.size.scrollbar.thin
                        radius: width / 2
                        color: flow.sheet ? "#55000000" : Theme.color.label.tertiary
                        opacity: parent.active && parent.size < 1 ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
                    }
                    background: null
                }
            }
        }

        // Text, in its page: in full screen, the page in the middle.
        Rectangle {
            visible: look.text
            x: look.full ? Math.round((parent.width - width) / 2) : 5
            y: look.bar
            width: look.full ? Math.min(806, parent.width - 10) : parent.width - 10
            height: parent.height - look.bar - 5
            radius: look.full ? 0 : Finder.lookInnerRadius
            color: Finder.lookPage
            Flickable {
                anchors.fill: parent
                anchors.margins: 1
                clip: true
                contentHeight: page.height
                boundsBehavior: Flickable.StopAtBounds
                TextEdit {
                    id: page
                    x: 7
                    width: parent.width - 14
                    // The first baseline 13 below the page's top, lines 13 apart.
                    topPadding: 12 - mono.ascent
                    bottomPadding: 12
                    text: look.text ? info.text : ""
                    textFormat: TextEdit.PlainText
                    readOnly: true
                    selectByMouse: true
                    selectionColor: Theme.textHighlight
                    selectedTextColor: Theme.color.label.primary
                    wrapMode: TextEdit.Wrap
                    font: mono.font
                    color: Theme.color.label.primary
                    renderType: Text.NativeRendering
                    Keys.onPressed: (event) => look.keyPressed(event)
                }
            }
            FontMetrics {
                id: mono
                font.family: "monospace"
                font.pixelSize: 11
            }
        }

        // Inline Audio & Video Player (macOS Quick Look media playback).
        MediaPlayer {
            id: qlPlayer
            source: (look.media && look.visible) ? info.fileUrl : ""
            audioOutput: AudioOutput { id: qlAudio; volume: 1.0 }
            videoOutput: qlVideoOut
            onSourceChanged: {
                if (source != "")
                    play();
                else
                    stop();
            }
            Component.onDestruction: stop()
        }
        Item {
            id: mediaFrame
            visible: look.media
            x: look.full ? 0 : 5
            y: look.full ? 0 : look.bar
            width: look.full ? parent.width : parent.width - 10
            height: look.full ? parent.height : parent.height - look.bar - 5

            Rectangle {
                visible: look.video
                anchors.fill: parent
                radius: look.full ? 0 : Finder.lookInnerRadius
                color: "#000000"
                clip: true

                VideoOutput {
                    id: qlVideoOut
                    anchors.fill: parent
                    fillMode: VideoOutput.PreserveAspectFit
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (qlPlayer.playbackState === MediaPlayer.PlayingState) qlPlayer.pause();
                        else qlPlayer.play();
                    }
                }
            }

            // Sleek macOS Quick Look Audio card (album art / icon + metadata).
            Item {
                visible: look.audio
                anchors { top: parent.top; left: parent.left; right: parent.right; bottom: mediaControls.top }
                Row {
                    anchors.centerIn: parent
                    spacing: 22
                    FileIcon {
                        size: 136
                        kind: "document"
                        badge: info.badge
                        tint: info.tint
                        thumb: info.thumb
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Column {
                        width: Math.min(320, mediaFrame.width - 210)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Label {
                            width: parent.width
                            text: info.title
                            font.pixelSize: 20
                            font.weight: 700
                            elide: Text.ElideMiddle
                            color: look.full ? "#e6e6e6" : Theme.color.label.primary
                        }
                        Label {
                            width: parent.width
                            text: info.sizeSummary
                            font.pixelSize: 13
                            color: look.full ? "#9a9a9a" : Theme.color.label.secondary
                        }
                        Label {
                            width: parent.width
                            text: qlPlayer.playbackState === MediaPlayer.PlayingState ? qsTr("Playing") : qsTr("Paused")
                            font.pixelSize: 12
                            color: Theme.accent.bg
                        }
                    }
                }
            }

            // Floating translucent macOS Quick Look Media Controls bar.
            Rectangle {
                id: mediaControls
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
                width: Math.min(460, parent.width - 28)
                height: 36
                radius: 18
                color: Qt.rgba(0.11, 0.11, 0.12, 0.82)
                border.width: 0.5
                border.color: Qt.rgba(1, 1, 1, 0.18)

                Row {
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    spacing: 10

                    Rectangle {
                        width: 24; height: 24; radius: 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: playBtnMa.containsMouse ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.12)
                        Label {
                            anchors.centerIn: parent
                            text: qlPlayer.playbackState === MediaPlayer.PlayingState ? "❚❚" : "▶"
                            font.pixelSize: 10
                            color: "#ffffff"
                        }
                        MouseArea {
                            id: playBtnMa
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (qlPlayer.playbackState === MediaPlayer.PlayingState) qlPlayer.pause();
                                else qlPlayer.play();
                            }
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: look.formatMediaMs(qlPlayer.position)
                        font.pixelSize: 11
                        font.features: ({ "tnum": 1 })
                        color: Qt.rgba(1, 1, 1, 0.85)
                    }

                    Item {
                        id: scrubTrack
                        width: Math.max(80, mediaControls.width - 178)
                        height: 24
                        anchors.verticalCenter: parent.verticalCenter
                        readonly property real frac: qlPlayer.duration > 0
                            ? Math.max(0, Math.min(1, qlPlayer.position / qlPlayer.duration)) : 0

                        Rectangle {
                            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                            height: 4
                            radius: 2
                            color: Qt.rgba(1, 1, 1, 0.24)
                            Rectangle {
                                width: parent.width * scrubTrack.frac
                                height: parent.height
                                radius: 2
                                color: "#ffffff"
                            }
                        }
                        Rectangle {
                            x: Math.max(0, Math.min(parent.width - width, parent.width * scrubTrack.frac - width / 2))
                            anchors.verticalCenter: parent.verticalCenter
                            width: 10; height: 10; radius: 5
                            color: "#ffffff"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            function seekAt(mx) {
                                if (qlPlayer.duration <= 0) return;
                                const f = Math.max(0, Math.min(1, mx / width));
                                qlPlayer.position = Math.round(f * qlPlayer.duration);
                            }
                            onPressed: mouse => seekAt(mouse.x)
                            onPositionChanged: mouse => { if (pressed) seekAt(mouse.x); }
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: look.formatMediaMs(qlPlayer.duration)
                        font.pixelSize: 11
                        font.features: ({ "tnum": 1 })
                        color: Qt.rgba(1, 1, 1, 0.65)
                    }

                    Rectangle {
                        width: 24; height: 24; radius: 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: muteBtnMa.containsMouse ? Qt.rgba(1, 1, 1, 0.22) : "transparent"
                        Label {
                            anchors.centerIn: parent
                            text: qlAudio.muted ? "🔇" : "🔊"
                            font.pixelSize: 11
                            color: "#ffffff"
                        }
                        MouseArea {
                            id: muteBtnMa
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: qlAudio.muted = !qlAudio.muted
                        }
                    }
                }
            }
        }

        // Anything else: its icon, and beside it its name, size and date.
        Item {
            visible: !look.picture && !look.text && !look.flowed && !look.firstPage && !look.media && !look.waiting
            // In full screen the small panel's layout, in the middle.
            x: look.full ? Math.round((parent.width - 576) / 2) : 0
            y: look.full ? Math.round((parent.height - 328) / 2) : 0
            width: look.full ? 576 : parent.width
            height: look.full ? 328 : parent.height
            FileIcon {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 48
                size: 256
                kind: info.isDir ? "folder" : "document"
                badge: info.badge
                tint: info.tint
                // An application's own icon.
                thumb: info.thumb.startsWith("image://icon/") ? info.thumb : ""
            }
            Label {
                id: bigName
                anchors.left: parent.left
                anchors.leftMargin: 298.5
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 150 - baselineOffset
                horizontalAlignment: Text.AlignLeft
                font.pixelSize: 23
                font.weight: 700
                text: info.title
                elide: Text.ElideMiddle
                color: look.full ? "#e6e6e6" : Theme.color.label.primary
            }
            Label {
                anchors.left: bigName.left
                anchors.right: bigName.right
                y: 175.5 - baselineOffset
                horizontalAlignment: Text.AlignLeft
                font.pixelSize: 13
                text: info.sizeSummary
                color: look.full ? "#9a9a9a" : Theme.color.label.secondary
            }
            Label {
                anchors.left: bigName.left
                anchors.right: bigName.right
                y: 199.5 - baselineOffset
                horizontalAlignment: Text.AlignLeft
                font.pixelSize: 13
                text: qsTr("Last modified %1").arg(info.modifiedSeconds)
                color: look.full ? "#9a9a9a" : Theme.color.label.secondary
            }
        }
    }
}
