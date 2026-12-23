import QtQuick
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
    signal toggleQueue()

    height: Look.playerHeight

    // Feathered drop shadow beneath floating glass capsule
    Repeater {
        model: [
            { dy: 10, pad: 8, a: Look.dark ? 0.30 : 0.05 },
            { dy: 4,  pad: 3, a: Look.dark ? 0.22 : 0.04 },
            { dy: 1,  pad: 0, a: Look.dark ? 0.14 : 0.03 },
        ]
        Rectangle {
            required property var modelData
            x: -modelData.pad
            y: modelData.dy - modelData.pad
            width: playerBar.width + 2 * modelData.pad
            height: playerBar.height + 2 * modelData.pad
            radius: Look.playerRadius + modelData.pad
            color: Qt.rgba(0, 0, 0, modelData.a)
        }
    }

    Rectangle {
        id: pill
        anchors.fill: parent
        radius: Look.playerRadius
        color: Look.playerFill
        border.width: 0.5
        border.color: Look.playerRim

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
                GradientStop { position: 0.0; color: Look.dark ? "#1effffff" : "#44ffffff" }
                GradientStop { position: 0.25; color: "transparent" }
                GradientStop { position: 0.78; color: "transparent" }
                GradientStop { position: 1.0; color: Look.dark ? "#16ffffff" : "#28ffffff" }
            }
        }

        // Left transport cluster
        Row {
            id: transport
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            spacing: 4

            component CtrlBtn: Item {
                id: cb
                property string glyph: ""
                property bool filled: false
                property bool active: false
                property real glyphSize: 16
                signal triggered()
                width: 28
                height: 28
                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: cbMouse.pressed ? (Look.dark ? "#30ffffff" : "#22000000")
                         : cbMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent"
                }
                Glyph {
                    anchors.centerIn: parent
                    name: cb.glyph
                    width: cb.glyphSize
                    height: cb.glyphSize
                    filled: cb.filled
                    color: cb.active ? Look.accent : ((Library.currentTrack && Library.currentTrack.path) || cb.glyph === "play" ? Look.ink : Look.tertiary)
                }
                MouseArea {
                    id: cbMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: cb.triggered()
                }
            }

            CtrlBtn { glyph: "shuffle"; active: Library.shuffle; glyphSize: 14; onTriggered: Library.shuffle = !Library.shuffle }
            CtrlBtn { glyph: "prev"; filled: true; glyphSize: 15; onTriggered: Library.previous() }
            CtrlBtn { glyph: Library.playing ? "pause" : "play"; filled: true; glyphSize: 18; onTriggered: Library.togglePlay() }
            CtrlBtn { glyph: "next"; filled: true; glyphSize: 15; onTriggered: Library.next() }
            CtrlBtn { glyph: "repeat"; active: Library.repeatMode !== "off"; glyphSize: 14; onTriggered: Library.cycleRepeat() }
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
                    x: 0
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
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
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
                            return Prefs.losslessStreaming === "hires" ? "Hi-Res Lossless" : "Lossless";
                        return "";
                    }

                    Text {
                        x: 0; y: 6
                        width: parent.width - 24
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: Library.currentTrack.title || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Look.ink
                        renderType: Text.NativeRendering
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
                            text: App.formatTime(Library.duration)
                            font.family: Theme.uiFont
                            font.pixelSize: 10
                            font.features: ({ "tnum": 1 })
                            color: Look.tertiary
                            renderType: Text.NativeRendering
                        }
                        Item {
                            id: scrub
                            anchors { left: elapsedLbl.right; leftMargin: 6; right: durLbl.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                            height: 12
                            readonly property real frac: Library.duration > 0 ? Math.max(0, Math.min(1, Library.position / Library.duration)) : 0

                            Rectangle {
                                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                                height: 3.5
                                radius: 1.75
                                color: Look.dark ? "#44ffffff" : "#22000000"
                                Rectangle {
                                    width: parent.width * scrub.frac
                                    height: parent.height
                                    radius: parent.radius
                                    color: Look.accent
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: mouse => Library.seek(Math.round((mouse.x / width) * Library.duration))
                                onPositionChanged: mouse => { if (pressed) Library.seek(Math.round(Math.max(0, Math.min(1, mouse.x / width)) * Library.duration)); }
                            }
                        }
                    }
                }
            }
        }

        // Right controls: Up Next queue + Volume speaker & slider
        Row {
            id: rightCluster
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            spacing: 8

            Item {
                width: 28
                height: 28
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: playerBar.queueOpen ? Look.accentSoft : (qMouse.containsMouse ? (Look.dark ? "#18ffffff" : "#10000000") : "transparent")
                }
                Glyph {
                    anchors.centerIn: parent
                    name: "queue"
                    width: 16
                    height: 16
                    color: playerBar.queueOpen ? Look.accent : Look.ink
                }
                MouseArea { id: qMouse; anchors.fill: parent; hoverEnabled: true; onClicked: playerBar.toggleQueue() }
            }

            Item {
                width: 24
                height: 28
                anchors.verticalCenter: parent.verticalCenter
                Glyph {
                    anchors.centerIn: parent
                    name: Library.muted || Library.volume <= 0.01 ? "muted" : "speaker"
                    width: 16
                    height: 16
                    color: Look.ink
                }
                MouseArea { anchors.fill: parent; onClicked: Library.muted = !Library.muted }
            }

            Item {
                id: volTrack
                width: 68
                height: 20
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    height: 3.5
                    radius: 1.75
                    color: Look.dark ? "#44ffffff" : "#22000000"
                    Rectangle {
                        width: parent.width * (Library.muted ? 0 : Library.volume)
                        height: parent.height
                        radius: parent.radius
                        color: Look.dark ? "#ffffff" : "#6e6e73"
                    }
                }
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, (Library.muted ? 0 : Library.volume) * parent.width - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 11
                    height: 11
                    radius: 5.5
                    color: "#ffffff"
                    border.width: 0.5
                    border.color: "#38000000"
                }
                MouseArea {
                    anchors.fill: parent
                    function apply(mx) {
                        Library.muted = false;
                        Library.volume = Math.max(0, Math.min(1, mx / width));
                    }
                    onPressed: mouse => apply(mouse.x)
                    onPositionChanged: mouse => { if (pressed) apply(mouse.x); }
                }
            }
        }
    }
}
