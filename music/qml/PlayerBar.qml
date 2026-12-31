import QtQuick
import QtQuick.Effects
import Ambrosia
import Music

// macOS 26.6.2 Music signature floating bottom Liquid Glass player pill:
// 56 pt tall, 28 pt full-capsule corners, feathered drop shadow, subtle inner specular rim.
// Left: Shuffle, Prev, Play/Pause, Next, Repeat
// Center: Album art + Title / Artist — Album + interactive scrub progress slider (or music emblem when idle)
// Right: Queue toggle, Speaker + Volume slider
Item {
    id: playerBar

    property bool queueOpen: false
    property bool lyricsOpen: false
    property bool volumeOpen: false
    property bool showRemaining: false
    signal toggleQueue()
    signal toggleLyrics()
    signal goToCurrent()

    height: Look.playerHeight

    // Smooth Gaussian drop shadow beneath the floating Liquid Glass capsule (no stepped halo rings)
    Rectangle {
        id: shadowSource
        anchors.fill: parent
        radius: Look.playerRadius
        color: Look.dark ? "#ff000000" : "#ffffffff"
        visible: false
    }
    MultiEffect {
        source: shadowSource
        anchors.fill: shadowSource
        shadowEnabled: true
        shadowBlur: 0.7
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 3
        shadowColor: Look.dark ? "#58000000" : "#1c000000"
        autoPaddingEnabled: true
    }

    Rectangle {
        id: pill
        // Keep the floating media player pill strictly physical LTR in Arabic RTL
        // (transport prev/play/next, left-to-right scrub timeline, and volume controls).
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: Look.playerRadius
        color: Look.playerFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Look.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.30))
            : Look.playerRim

        // Crisp vertical Liquid Glass specular meniscus highlight
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: parent.radius - 0.5
            color: "transparent"
            border.width: 1
            border.color: Look.playerInnerRim
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: parent.radius - 1
            gradient: Gradient {
                GradientStop { position: 0.0; color: Look.dark ? "#0effffff" : "#44ffffff" }
                GradientStop { position: 0.25; color: "transparent" }
                GradientStop { position: 0.78; color: "transparent" }
                GradientStop { position: 1.0; color: Look.dark ? "#0cffffff" : "#28ffffff" }
            }
        }

        // Left transport cluster (centers at x=23, 50.5, 83.8, 115.8, 143 pt matching macOS 27.3 Music)
        Row {
            id: transport
            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
            spacing: 0

            component CtrlBtn: Item {
                id: cb
                property string glyph: ""
                property string label: ""
                property bool filled: false
                property bool active: false
                property bool subtle: false
                property real glyphSize: 16
                property real strokeWidth: 1.55
                signal triggered()
                width: 28
                height: 34
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: label || glyph
                Accessible.checked: active
                Keys.onSpacePressed: (event) => { cb.triggered(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } cb.triggered(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } cb.triggered(); event.accepted = true; }
                Rectangle {
                    anchors.fill: parent
                    radius: 15
                    color: cbMouse.pressed ? (Look.dark ? "#30ffffff" : "#22000000")
                         : cbMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent"
                    border.width: cb.activeFocus ? 2 : 0
                    border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent
                    name: cb.glyph
                    width: cb.glyphSize
                    height: cb.glyphSize
                    filled: cb.filled
                    strokeWidth: cb.strokeWidth
                    color: cb.active ? Look.accent
                         : (Library.currentTrack && Library.currentTrack.path) ? Look.ink
                         : cb.subtle ? (Look.dark ? "#929194" : "#a8a8aa")
                         : (Look.dark ? "#a8a7aa" : "#959597")
                }
                MouseArea {
                    id: cbMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: cb.triggered()
                }
            }

            CtrlBtn { glyph: "shuffle"; label: "Shuffle"; active: Library.shuffle; subtle: true; glyphSize: 16; strokeWidth: 1.5; width: 24; onTriggered: Library.shuffle = !Library.shuffle }
            CtrlBtn { glyph: "prev"; label: "Previous"; filled: true; glyphSize: 25; width: 31; onTriggered: Library.previous() }
            CtrlBtn { glyph: Library.playing ? "pause" : "play"; label: Library.playing ? "Pause" : "Play"; filled: true; glyphSize: 26.5; width: 35; onTriggered: Library.togglePlay() }
            CtrlBtn { glyph: "next"; label: "Next"; filled: true; glyphSize: 25; width: 30; onTriggered: Library.next() }
            CtrlBtn {
                id: repeatBtn
                glyph: "repeat"
                label: Library.repeatMode === "one" ? "Repeat One" : Library.repeatMode === "all" ? "Repeat All" : "Repeat Off"
                active: Library.repeatMode !== "off"
                subtle: true
                glyphSize: 15
                strokeWidth: 1.5
                width: 24
                onTriggered: Library.cycleRepeat()
                Rectangle {
                    visible: Library.repeatMode === "one"
                    anchors { right: parent.right; top: parent.top; rightMargin: 2; topMargin: 2 }
                    width: 11
                    height: 11
                    radius: 5.5
                    color: Look.accent
                    Text {
                        anchors.centerIn: parent
                        text: "1"
                        font.family: Theme.uiFont
                        font.pixelSize: 8
                        font.weight: Font.Bold
                        color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                }
            }
        }

        // Center Now Playing LCD (or idle music note emblem matching macOS 26.6.2 Music!)
        Item {
            id: centerLcd
            anchors {
                left: transport.right; leftMargin: 14
                right: rightCluster.left; rightMargin: 14
                top: parent.top; bottom: parent.bottom
            }

            // Idle emblem when nothing is playing
            Glyph {
                visible: !(Library.currentTrack && Library.currentTrack.path)
                anchors.centerIn: parent
                name: "note"
                width: 22
                height: 22
                color: Look.tertiary
            }

            // Active track display + scrub progress bar
            Item {
                visible: !!(Library.currentTrack && Library.currentTrack.path)
                anchors.fill: parent

                Rectangle {
                    id: cover
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 38
                    height: 38
                    radius: 7
                    color: Look.dark ? "#3a3938" : "#d8d8dc"
                    clip: true

                    Glyph {
                        visible: artImg.status !== Image.Ready
                        anchors.centerIn: parent
                        name: "note"
                        width: 18
                        height: 18
                        color: Look.secondary
                    }
                    Image {
                        id: artImg
                        anchors.fill: parent
                        source: Library.currentTrack.art || ""
                        sourceSize: Qt.size(88, 88)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: playerBar.goToCurrent()
                    }
                }

                Item {
                    id: lcdMeta
                    anchors { left: cover.right; leftMargin: 10; right: parent.right; top: parent.top; bottom: parent.bottom }

                    readonly property bool fav: (Library.favorites, Library.isFavorite(Library.currentTrack.path || ""))
                    readonly property string qualityBadge: {
                        if (!Prefs.losslessAudio) return "";
                        const p = String((Library.currentTrack && Library.currentTrack.path) || "");
                        if (/\.(dsf|dff)$/i.test(p)) return "Hi-Res Lossless";
                        if (/\.(flac|alac|wav|aiff|aif|ape|wv)$/i.test(p))
                            return (Number((Library.currentTrack && Library.currentTrack.sampleRate) || 0) > 48000 || Prefs.losslessStreaming === "hires") ? "Hi-Res Lossless" : "Lossless";
                        return "";
                    }

                    Text {
                        x: 0; y: 6
                        width: parent.width - 24
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: Library.currentTrack.title || ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Look.ink
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: playerBar.goToCurrent()
                        }
                    }
                    Text {
                        anchors { right: parent.right; top: parent.top; topMargin: 4 }
                        width: 20
                        horizontalAlignment: Text.AlignHCenter
                        text: lcdMeta.fav ? "★" : "☆"
                        font.family: Theme.uiFont
                        font.pixelSize: 14
                        color: lcdMeta.fav ? Look.accent : Look.tertiary
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (Library.currentTrack.path) Library.toggleFavorite(Library.currentTrack.path)
                        }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 22
                        spacing: 6
                        width: Math.min(parent.width, subText.implicitWidth + (losslessPill.visible ? losslessPill.width + 6 : 0))
                        Text {
                            id: subText
                            width: Math.min(implicitWidth, parent.width - (losslessPill.visible ? losslessPill.width + 6 : 0))
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: (Library.currentTrack.artist || "") + (Library.currentTrack.album ? " — " + Library.currentTrack.album : "")
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: Look.secondary
                            renderType: Text.NativeRendering
                        }
                        Rectangle {
                            id: losslessPill
                            visible: lcdMeta.qualityBadge !== ""
                            anchors.verticalCenter: parent.verticalCenter
                            width: losslessLbl.implicitWidth + 8
                            height: 14
                            radius: 3
                            color: Look.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                            Text {
                                id: losslessLbl
                                anchors.centerIn: parent
                                text: lcdMeta.qualityBadge
                                font.family: Theme.uiFont
                                font.pixelSize: 9
                                font.weight: Font.DemiBold
                                color: Look.secondary
                                renderType: Text.NativeRendering
                            }
                        }
                    }

                    // Elapsed time + scrub bar + duration
                    Item {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 6 }
                        height: 14

                        Text {
                            id: elapsedLbl
                            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                            text: App.formatTime(Library.position)
                            font.family: Theme.uiFont
                            font.pixelSize: 10
                            font.features: ({ "tnum": 1 })
                            color: Look.tertiary
                            renderType: Text.NativeRendering
                        }
                        Text {
                            id: durLbl
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            text: playerBar.showRemaining
                                ? ("-" + App.formatTime(Math.max(0, Library.duration - Library.position)))
                                : App.formatTime(Library.duration)
                            font.family: Theme.uiFont
                            font.pixelSize: 10
                            font.features: ({ "tnum": 1 })
                            color: Look.tertiary
                            renderType: Text.NativeRendering
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -3
                                cursorShape: Qt.PointingHandCursor
                                onClicked: playerBar.showRemaining = !playerBar.showRemaining
                            }
                        }
                        Item {
                            id: scrub
                            anchors { left: elapsedLbl.right; leftMargin: 6; right: durLbl.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                            height: 12
                            readonly property real frac: Library.duration > 0 ? Math.max(0, Math.min(1, Library.position / Library.duration)) : 0
                            activeFocusOnTab: Library.duration > 0
                            Accessible.role: Accessible.Slider
                            Accessible.name: "Playback Position"
                            Keys.onLeftPressed: (event) => { if (Library.duration > 0) { Library.seek(Math.max(0, Library.position - 5000)); event.accepted = true; } }
                            Keys.onRightPressed: (event) => { if (Library.duration > 0) { Library.seek(Math.min(Library.duration, Library.position + 5000)); event.accepted = true; } }
                            Keys.onPressed: (event) => {
                                if (Library.duration <= 0) return;
                                if (event.key === Qt.Key_Home) { Library.seek(0); event.accepted = true; }
                                else if (event.key === Qt.Key_End) { Library.seek(Library.duration); event.accepted = true; }
                            }

                            Rectangle {
                                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                                height: 3.5
                                radius: 1.75
                                color: Look.dark ? "#44ffffff" : "#22000000"
                                border.width: scrub.activeFocus ? 1.5 : 0
                                border.color: Theme.accent.bg
                                Rectangle {
                                    width: parent.width * scrub.frac
                                    height: parent.height
                                    radius: parent.radius
                                    color: Look.accent
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: mouse => Library.seek(Math.round(Math.max(0, Math.min(1, mouse.x / Math.max(1, width))) * Library.duration))
                                onPositionChanged: mouse => { if (pressed) Library.seek(Math.round(Math.max(0, Math.min(1, mouse.x / Math.max(1, width))) * Library.duration)); }
                            }
                        }
                    }
                }
            }
        }

        // Right controls: Lyrics, Queue, AirPlay, Volume (macOS 27.3 4-icon cluster, 37 pt pitch)
        Row {
            id: rightCluster
            anchors { right: parent.right; rightMargin: 13; verticalCenter: parent.verticalCenter }
            spacing: 7

            Item {
                id: lyricsBtn
                width: 30; height: 30
                anchors.verticalCenter: parent.verticalCenter
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: "Lyrics"
                Accessible.checked: playerBar.lyricsOpen
                Keys.onSpacePressed: (event) => { playerBar.lyricsOpen = !playerBar.lyricsOpen; playerBar.toggleLyrics(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } playerBar.lyricsOpen = !playerBar.lyricsOpen; playerBar.toggleLyrics(); event.accepted = true; }
                Rectangle {
                    anchors.fill: parent; radius: 15
                    color: playerBar.lyricsOpen ? Look.accentSoft : (lyrMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent")
                    border.width: lyricsBtn.activeFocus ? 2 : 0; border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent; name: "lyrics"; width: 21; height: 21; strokeWidth: 1.65
                    color: playerBar.lyricsOpen ? Look.accent : (Look.dark ? "#ffffff" : "#000000")
                }
                MouseArea { id: lyrMouse; anchors.fill: parent; hoverEnabled: true; onClicked: { playerBar.lyricsOpen = !playerBar.lyricsOpen; playerBar.toggleLyrics(); } }
            }

            Item {
                id: queueBtn
                width: 30; height: 30
                anchors.verticalCenter: parent.verticalCenter
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: "Playing Next"
                Accessible.checked: playerBar.queueOpen
                Keys.onSpacePressed: (event) => { playerBar.toggleQueue(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } playerBar.toggleQueue(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } playerBar.toggleQueue(); event.accepted = true; }
                Rectangle {
                    anchors.fill: parent
                    radius: 15
                    color: playerBar.queueOpen ? Look.accentSoft : (qMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent")
                    border.width: queueBtn.activeFocus ? 2 : 0
                    border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent
                    name: "queue"
                    width: 21
                    height: 21
                    strokeWidth: 1.65
                    color: playerBar.queueOpen ? Look.accent : (Look.dark ? "#ffffff" : "#000000")
                }
                MouseArea { id: qMouse; anchors.fill: parent; hoverEnabled: true; onClicked: playerBar.toggleQueue() }
            }

            Item {
                id: airplayBtn
                width: 30; height: 30
                anchors.verticalCenter: parent.verticalCenter
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: "Audio Output"
                Keys.onSpacePressed: (event) => { playerBar.volumeOpen = !playerBar.volumeOpen; event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } playerBar.volumeOpen = !playerBar.volumeOpen; event.accepted = true; }
                Rectangle {
                    anchors.fill: parent; radius: 15
                    color: apMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent"
                    border.width: airplayBtn.activeFocus ? 2 : 0; border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent; name: "airplay"; width: 21.5; height: 21.5; strokeWidth: 1.45
                    color: Look.dark ? "#ffffff" : "#000000"
                }
                MouseArea { id: apMouse; anchors.fill: parent; hoverEnabled: true; onClicked: playerBar.volumeOpen = !playerBar.volumeOpen }
            }

            Item {
                id: muteBtn
                width: 30; height: 30
                anchors.verticalCenter: parent.verticalCenter
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: Library.muted ? "Unmute" : "Volume"
                Keys.onSpacePressed: (event) => { playerBar.volumeOpen = !playerBar.volumeOpen; event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Library.muted = !Library.muted; event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Library.muted = !Library.muted; event.accepted = true; }
                Rectangle {
                    anchors.fill: parent; radius: 15
                    color: playerBar.volumeOpen ? Look.accentSoft : (volBtnMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent")
                    border.width: muteBtn.activeFocus ? 2 : 0; border.color: Theme.accent.bg
                }
                Glyph {
                    anchors.centerIn: parent
                    name: Library.muted || Library.volume <= 0.01 ? "muted" : "speaker"
                    width: 24.5; height: 24.5; strokeWidth: 1.5
                    color: playerBar.volumeOpen ? Look.accent : (Look.dark ? "#f8f7f7" : "#414141")
                }
                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: (wheel) => {
                        if (wheel.angleDelta.y !== 0) {
                            Library.muted = false;
                            Library.volume = Math.max(0, Math.min(1, Library.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
                            wheel.accepted = true;
                        }
                    }
                }
                MouseArea {
                    id: volBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) Library.muted = !Library.muted;
                        else playerBar.volumeOpen = !playerBar.volumeOpen;
                    }
                }
            }
        }

        // Pop-up volume slider pill above Speaker button when toggled
        Rectangle {
            id: volPopover
            visible: playerBar.volumeOpen
            anchors { right: parent.right; rightMargin: 12; bottom: parent.top; bottomMargin: 10 }
            width: 148; height: 36; radius: 18
            color: Look.playerFill
            border.width: 0.5; border.color: Look.playerRim
            z: 20

            Row {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                spacing: 8
                Item {
                    width: 18; height: 18; anchors.verticalCenter: parent.verticalCenter
                    Glyph { anchors.centerIn: parent; name: Library.muted || Library.volume <= 0.01 ? "muted" : "speaker"; width: 15; height: 15; color: Look.secondary }
                    MouseArea { anchors.fill: parent; onClicked: Library.muted = !Library.muted }
                }
                Item {
                    id: volTrack
                    width: parent.width - 26; height: 20
                    anchors.verticalCenter: parent.verticalCenter
                    activeFocusOnTab: volPopover.visible
                    Accessible.role: Accessible.Slider
                    Accessible.name: "Volume"
                    function nudgeVol(delta) {
                        Library.muted = false;
                        Library.volume = Math.max(0, Math.min(1, Library.volume + delta));
                    }
                    Keys.onLeftPressed: (event) => { nudgeVol(-0.05); event.accepted = true; }
                    Keys.onRightPressed: (event) => { nudgeVol(0.05); event.accepted = true; }
                    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } playerBar.volumeOpen = false; event.accepted = true; }
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                        height: 3.5; radius: 1.75
                        color: Look.dark ? "#44ffffff" : "#22000000"
                        Rectangle {
                            width: parent.width * (Library.muted ? 0 : Library.volume)
                            height: parent.height; radius: parent.radius
                            color: Look.dark ? "#ffffff" : "#6e6e73"
                        }
                    }
                    Rectangle {
                        id: volKnob
                        x: Math.max(0, Math.min(parent.width - width, (Library.muted ? 0 : Library.volume) * parent.width - width / 2))
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12; height: 12; radius: 6
                        color: "#ffffff"
                        border.width: 0.5; border.color: "#38000000"
                    }
                    MouseArea {
                        anchors.fill: parent
                        function apply(mx) {
                            Library.muted = false;
                            Library.volume = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                        }
                        onPressed: mouse => apply(mouse.x)
                        onPositionChanged: mouse => { if (pressed) apply(mouse.x); }
                    }
                }
            }
        }
    }
}
