import QtQuick
import QtQuick.Effects
import QtQuick.Window
import QtMultimedia
import Ambrosia
import Photos
import "photos.mjs" as Logic

// Floating always-on-top Picture-in-Picture video window for Photos.
Window {
    id: pipWin

    property url videoUrl: ""
    property string videoPath: ""
    property bool muted: false
    property real volume: 1.0
    property bool looping: Prefs.loopVideo
    property real playbackRate: 1.0
    property int pendingSeek: -1
    property bool pendingPlay: true

    readonly property bool playing: player.playbackState === MediaPlayer.PlayingState

    signal returnToPhotos(string path, int position, bool wasPlaying)
    signal closedPip()

    function openVideo(url, path, pos, shouldPlay) {
        videoUrl = url;
        videoPath = path;
        pendingSeek = Math.max(0, Math.round(pos));
        pendingPlay = shouldPlay;
        show();
        raise();
        if (player.source === url && player.mediaStatus >= MediaPlayer.LoadedMedia) {
            applyPending();
        } else {
            player.source = url;
        }
    }

    function applyPending() {
        if (pendingSeek >= 0) {
            player.position = pendingSeek;
            pendingSeek = -1;
        }
        if (pendingPlay)
            player.play();
        else
            player.pause();
    }

    function togglePlay() {
        if (playing)
            player.pause();
        else
            player.play();
    }

    function closeAndStop() {
        player.stop();
        videoPath = "";
        hide();
        closedPip();
    }

    function restoreBack() {
        const p = videoPath;
        const pos = Math.round(player.position);
        const was = playing;
        player.stop();
        videoPath = "";
        hide();
        returnToPhotos(p, pos, was);
    }

    width: 384
    height: 216
    minimumWidth: 240
    minimumHeight: 135
    maximumWidth: 768
    maximumHeight: 432
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    title: qsTr("Picture in Picture")

    onVisibleChanged: {
        if (visible)
            App.decorate(pipWin, 14);
        else
            player.pause();
    }
    onClosing: (close) => {
        close.accepted = false;
        closeAndStop();
    }

    Shortcut {
        sequences: ["Ctrl+W", "Meta+W"]
        enabled: pipWin.visible
        onActivated: pipWin.closeAndStop()
    }

    Rectangle {
        id: pipMask
        anchors.fill: parent
        radius: 14
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: surface
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: 14
        color: "#0e0e0e"
        clip: true
        focus: true
        layer.enabled: !App.offscreen
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: pipMask
        }

        Keys.onSpacePressed: (event) => { pipWin.togglePlay(); event.accepted = true; }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } pipWin.closeAndStop(); event.accepted = true; }
        Keys.onLeftPressed: (event) => { player.position = Math.max(0, player.position - 5000); event.accepted = true; }
        Keys.onRightPressed: (event) => { player.position = Math.min(player.duration, player.position + 5000); event.accepted = true; }
        Keys.onUpPressed: (event) => { pipWin.muted = false; pipWin.volume = Math.min(1.0, pipWin.volume + 0.1); event.accepted = true; }
        Keys.onDownPressed: (event) => { pipWin.volume = Math.max(0.0, pipWin.volume - 0.1); event.accepted = true; }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_M && !(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))) {
                pipWin.muted = !pipWin.muted;
                event.accepted = true;
            }
        }

        DragHandler {
            target: null
            onActiveChanged: if (active) pipWin.startSystemMove()
        }

        HoverHandler { id: hover }

        MediaPlayer {
            id: player
            loops: pipWin.looping ? MediaPlayer.Infinite : 1
            playbackRate: pipWin.playbackRate
            videoOutput: out
            audioOutput: AudioOutput {
                muted: pipWin.muted
                volume: pipWin.volume
            }
            onMediaStatusChanged: {
                if (mediaStatus === MediaPlayer.LoadedMedia || mediaStatus === MediaPlayer.BufferedMedia)
                    pipWin.applyPending();
            }
        }

        VideoOutput {
            id: out
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectFit
        }

        // Hover / paused controls overlay.
        Item {
            id: chrome
            anchors.fill: parent
            opacity: (!pipWin.playing || hover.hovered || pipScrub.pressed) ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160 } }

            // Soft vignette for contrast behind controls.
            Rectangle {
                anchors.fill: parent
                radius: 14
                color: "#44000000"
            }

            // Top-left Close button.
            Rectangle {
                x: 10
                y: 10
                width: 26
                height: 26
                radius: 13
                color: closeMa.pressed ? "#77ffffff" : closeMa.containsMouse ? "#55ffffff" : "#99242424"
                border.width: 0.5
                border.color: "#33ffffff"
                Glyph { anchors.centerIn: parent; name: "close"; size: 13; color: "white" }
                MouseArea {
                    id: closeMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: pipWin.closeAndStop()
                }
            }

            // Top-right Return to Photos window button.
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 10
                y: 10
                width: 26
                height: 26
                radius: 13
                color: returnMa.pressed ? "#77ffffff" : returnMa.containsMouse ? "#55ffffff" : "#99242424"
                border.width: 0.5
                border.color: "#33ffffff"
                Glyph { anchors.centerIn: parent; name: "pipExit"; size: 14; color: "white" }
                MouseArea {
                    id: returnMa
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: pipWin.restoreBack()
                }
            }

            // Center transport cluster (-15s, Play/Pause, +15s).
            Row {
                anchors.centerIn: parent
                spacing: 14

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34; height: 34; radius: 17
                    color: backMa.pressed ? "#55ffffff" : backMa.containsMouse ? "#38ffffff" : "#99242424"
                    border.width: 0.5; border.color: "#33ffffff"
                    Label { anchors.centerIn: parent; text: "-15"; font.pixelSize: 11; font.weight: 600; color: "white" }
                    MouseArea {
                        id: backMa; anchors.fill: parent; hoverEnabled: true
                        onClicked: player.position = Math.max(0, player.position - 15000)
                    }
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44; height: 44; radius: 22
                    color: playMa.pressed ? "#66ffffff" : playMa.containsMouse ? "#44ffffff" : "#aa242424"
                    border.width: 0.5; border.color: "#44ffffff"
                    Glyph { anchors.centerIn: parent; name: pipWin.playing ? "pause" : "play"; size: 22; color: "white" }
                    MouseArea {
                        id: playMa; anchors.fill: parent; hoverEnabled: true
                        onClicked: pipWin.togglePlay()
                    }
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34; height: 34; radius: 17
                    color: fwdMa.pressed ? "#55ffffff" : fwdMa.containsMouse ? "#38ffffff" : "#99242424"
                    border.width: 0.5; border.color: "#33ffffff"
                    Label { anchors.centerIn: parent; text: "+15"; font.pixelSize: 11; font.weight: 600; color: "white" }
                    MouseArea {
                        id: fwdMa; anchors.fill: parent; hoverEnabled: true
                        onClicked: player.position = Math.min(player.duration, player.position + 15000)
                    }
                }
            }

            // Bottom scrubber + time + mute button.
            Item {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 12
                anchors.rightMargin: 18
                anchors.bottomMargin: 8
                height: 24

                Label {
                    id: pipTime
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 36
                    text: Logic.clock(player.position)
                    font.pixelSize: 11
                    font.weight: 500
                    font.features: ({ "tnum": 1 })
                    color: "white"
                }
                Item {
                    id: pipTrack
                    x: 42
                    width: parent.width - 74
                    height: parent.height
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: 2
                        color: "#55ffffff"
                        Rectangle {
                            width: player.duration > 0 ? Math.round(parent.width * Math.min(1, player.position / player.duration)) : 0
                            height: parent.height
                            radius: 2
                            color: "white"
                        }
                    }
                    MouseArea {
                        id: pipScrub
                        anchors.fill: parent
                        anchors.margins: -4
                        function seek(mx) {
                            if (player.duration > 0)
                                player.position = Math.round(Math.max(0, Math.min(1, (mx - 4) / pipTrack.width)) * player.duration);
                        }
                        onPressed: (mouse) => seek(mouse.x)
                        onPositionChanged: (mouse) => { if (pressed) seek(mouse.x); }
                    }
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24; height: 24; radius: 12
                    color: muteMa.pressed ? "#55ffffff" : muteMa.containsMouse ? "#33ffffff" : "transparent"
                    Glyph { anchors.centerIn: parent; name: pipWin.muted ? "speakerOff" : "speaker"; size: 15; color: "white" }
                    MouseArea {
                        id: muteMa; anchors.fill: parent; hoverEnabled: true
                        onClicked: pipWin.muted = !pipWin.muted
                    }
                }
            }

            // Bottom-right resize grip.
            MouseArea {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: 16
                height: 16
                cursorShape: Qt.SizeFDiagCursor
                onPressed: pipWin.startSystemResize(Qt.RightEdge | Qt.BottomEdge)
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: "transparent"
        border.width: 1
        border.color: "#38ffffff"
        z: 999
    }
}
