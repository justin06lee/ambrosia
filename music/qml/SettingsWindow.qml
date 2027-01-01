import QtQuick
import QtQuick.Window
import Ambrosia
import Music

// Music Settings (Music ▸ Settings…, ⌘,), calibrated to macOS 27.3 Golden Gate
// PreferencesWindow true-sRGB palette (4 tabs: General, Playback, Files, Advanced).
PreferencesWindow {
    id: settings
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    dark: App.dark
    forceActive: App.active
    wide: tabs[current]?.wide ?? 794
    ground: dark ? "#242222" : "#ffffff"
    strip: dark ? "#312e2d" : "#ffffff"
    hairline: dark ? "#3a3837" : "#e8e8e8"
    tabs: [
        { title: qsTr("General"), glyph: "gear", page: general, wide: 680 },
        { title: qsTr("Playback"), glyph: "play", page: playback, wide: 640 },
        { title: qsTr("Files"), glyph: "folder", page: files, wide: 794 },
        { title: qsTr("Advanced"), glyph: "gears", page: advanced, wide: 882 },
    ]

    readonly property color btnFace: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color sliderTrack: dark ? "#393838" : "#e6e6e6"
    readonly property color sliderFillInactive: dark ? "#565454" : "#c5c5c5"

    component Label13: Text {
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component Caption11: Text {
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    component RightLabel: Text {
        property real rightEdge: 154
        property real topY: 0
        width: Math.min(implicitWidth, Math.max(40, rightEdge - 12))
        anchors.left: parent.left
        anchors.leftMargin: rightEdge - width
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        y: topY
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component FlatButton: Rectangle {
        id: fb
        property string text: ""
        property bool primary: false
        signal clicked()
        height: 24
        radius: 6
        opacity: enabled ? 1.0 : 0.45
        color: fb.primary
            ? (settings.looksActive ? settings.accent : settings.btnFace)
            : ((ma.pressed && enabled) ? settings.btnPressed : settings.btnFace)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: fb.primary ? (settings.dark ? "#ffffff" : "#1c1c1e") : (settings.dark ? "#9a9a9a" : "#444444")
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Button
        Accessible.name: text
        Keys.onSpacePressed: if (enabled) fb.clicked()
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) fb.clicked(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) fb.clicked(); }
        Rectangle {
            visible: fb.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: fb.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: Qt.alpha(Theme.accent.bg, 0.65)
        }
        Text {
            id: fbLbl
            anchors.centerIn: parent
            text: fb.text
            color: (fb.primary && settings.looksActive) ? "#ffffff" : settings.colors.label.primary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        implicitWidth: Math.max(66, fbLbl.implicitWidth + 20)
        MouseArea {
            id: ma
            anchors.fill: parent
            enabled: fb.enabled
            onClicked: fb.clicked()
        }
    }

    component Check: PrefCheck {
        dark: settings.dark
        front: settings.looksActive
        offFill: settings.chkOff
    }

    component Popup: PrefPopup {
        dark: settings.dark
        color: settings.btnFace
        height: 24
    }

    component HelpCircle: Rectangle {
        id: helpBtn
        property string helpTitle: qsTr("Music Help")
        property string helpBody: ""
        width: 24; height: 24; radius: 12
        color: helpArea.containsMouse ? Qt.lighter(settings.btnFace, settings.dark ? 1.2 : 0.94) : settings.btnFace
        Accessible.role: Accessible.Button
        Accessible.name: helpTitle
        Text {
            anchors.centerIn: parent
            text: "?"
            color: settings.colors.label.primary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 500
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: helpArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: settings.showHelp(helpBtn.helpTitle, helpBtn.helpBody)
        }
    }

    // Tab 1: General
    Component {
        id: general
        Item {
            implicitHeight: 350

            RightLabel { rightEdge: 174; topY: 20; text: qsTr("Library:") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 20
                text: qsTr("Sync Cloud Music Library")
                checked: false
                enabled: false // Unavailable: no Cloud Music Library sync backend
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 198; y: 42; width: 450; wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignLeft
                color: settings.colors.label.secondary
                text: qsTr("Cloud Music Library syncing is not available yet.")
            }
            Check {
                objectName: "musicAutoDownloadsCheck"
                anchors.left: parent.left; anchors.leftMargin: 180; y: 78
                text: qsTr("Automatic Downloads")
                checked: false
                enabled: false // Unavailable: no cloud or store music download backend
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 198; y: 100; width: 444
                horizontalAlignment: Text.AlignLeft
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available. Music plays local files and has no cloud download backend.")
            }

            RightLabel { rightEdge: 174; topY: 132; text: qsTr("Show:") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 132
                text: "Apple Music"
                checked: Prefs.showAppleMusic
                onToggled: Prefs.showAppleMusic = !Prefs.showAppleMusic
            }
            Check {
                objectName: "musicStarRatingsCheck"
                anchors.left: parent.left; anchors.leftMargin: 180; y: 158
                text: qsTr("Star ratings")
                checked: Prefs.showStarRatings
                onToggled: Prefs.showStarRatings = !Prefs.showStarRatings
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 184
                text: qsTr("Songs list checkboxes")
                checked: Prefs.songsListCheckboxes
                onToggled: Prefs.songsListCheckboxes = !Prefs.songsListCheckboxes
            }

            RightLabel { rightEdge: 174; topY: 218; text: qsTr("List Size:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 214; width: 110
                items: [
                    { text: qsTr("Small"), value: "small" },
                    { text: qsTr("Medium"), value: "medium" },
                    { text: qsTr("Large"), value: "large" },
                ]
                current: Prefs.listSize
                onChosen: (v) => Prefs.listSize = v
            }

            RightLabel { rightEdge: 174; topY: 254; text: qsTr("Notifications:") }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 254
                text: qsTr("When song changes")
                checked: Prefs.notifyOnSongChange
                onToggled: Prefs.notifyOnSongChange = !Prefs.notifyOnSongChange
            }

            Rectangle { x: 0; y: 289.5; width: parent.width; height: 1; color: settings.sepColor }
            HelpCircle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 303
                helpTitle: qsTr("General Music Settings")
                helpBody: qsTr("Configure your Music library name, automatic downloads, star ratings, and library sync options. Use File ▸ Library to import or export M3U/M3U8 playlists.")
            }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 98; y: 303; width: 66; text: qsTr("Cancel"); onClicked: settings.close() }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 20; y: 303; width: 66; text: qsTr("OK"); primary: true; onClicked: settings.close() }
        }
    }

    // Tab 2: Playback
    Component {
        id: playback
        Item {
            implicitHeight: 452

            Check {
                objectName: "musicCrossfadeCheck"
                anchors.left: parent.left; anchors.leftMargin: 125; y: 20
                text: qsTr("Crossfade Songs")
                checked: Prefs.crossfadeSongs
                onToggled: Prefs.crossfadeSongs = !Prefs.crossfadeSongs
            }
            Label13 { anchors.left: parent.left; anchors.leftMargin: 143; y: 48; text: qsTr("Crossfade Duration:") }
            Item {
                id: cfSlider
                anchors.left: parent.left; anchors.leftMargin: 286; y: 48; width: 243; height: 16
                activeFocusOnTab: true
                Accessible.role: Accessible.Slider
                Accessible.name: qsTr("Crossfade Duration")
                Keys.onLeftPressed: Prefs.crossfadeSeconds = Math.max(1, Prefs.crossfadeSeconds - 1)
                Keys.onRightPressed: Prefs.crossfadeSeconds = Math.min(12, Prefs.crossfadeSeconds + 1)
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Home) { Prefs.crossfadeSeconds = 1; event.accepted = true; }
                    else if (event.key === Qt.Key_End) { Prefs.crossfadeSeconds = 12; event.accepted = true; }
                }
                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true
                    Rectangle {
                        visible: cfSlider.activeFocus && cfSlider.focusReason === Qt.TabFocusReason
                        x: -3; y: -2; width: parent.width + 6; height: 20; radius: 10
                        color: "transparent"; border.width: 2; border.color: settings.accent
                    }
                    Rectangle { y: 5; width: parent.width; height: 6; radius: 3; color: settings.sliderTrack }
                    Rectangle {
                        y: 5
                        width: ((Prefs.crossfadeSeconds - 1) / 11) * (cfSlider.width - 20) + 10
                        height: 6; radius: 3
                        color: settings.looksActive ? settings.accent : settings.sliderFillInactive
                    }
                    Rectangle {
                        x: ((Prefs.crossfadeSeconds - 1) / 11) * (cfSlider.width - width)
                        y: 0; width: 20; height: 16; radius: 8; color: "#ffffff"
                        border.width: 0.5; border.color: settings.dark ? "#40000000" : "#22000000"
                    }
                    MouseArea {
                        anchors.fill: parent
                        function pick(mx) {
                            const t = Math.max(0, Math.min(1, (mx - 10) / (cfSlider.width - 20)));
                            Prefs.crossfadeSeconds = 1 + Math.round(t * 11);
                        }
                        onPressed: (m) => pick(m.x)
                        onPositionChanged: (m) => { if (pressed) pick(m.x); }
                    }
                }
            }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 284; y: 68; text: "1"; color: settings.colors.label.secondary }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 385; y: 68; text: qsTr("%1 seconds").arg(Prefs.crossfadeSeconds); color: settings.colors.label.secondary }
            Caption11 { anchors.left: parent.left; anchors.leftMargin: 515; y: 68; text: "12"; color: settings.colors.label.secondary }

            Check {
                objectName: "musicSoundEnhancerCheck"
                anchors.left: parent.left; anchors.leftMargin: 125; y: 98
                text: qsTr("Sound Enhancer")
                checked: false
                enabled: false // Unavailable: no audio DSP sound-enhancer backend
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 258; y: 100
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available")
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 125; y: 126
                text: qsTr("Sound Check")
                checked: Prefs.soundCheck
                onToggled: Prefs.soundCheck = !Prefs.soundCheck
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 143; y: 148
                color: settings.colors.label.secondary
                text: qsTr("Automatically adjusts song playback volume to the same level.")
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 176.5; height: 1; color: settings.sepColor }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 143; y: 192; text: qsTr("Audio Quality"); font.weight: 600 }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 125; y: 218
                text: qsTr("Enable Lossless Audio")
                checked: Prefs.losslessAudio
                onToggled: Prefs.losslessAudio = !Prefs.losslessAudio
            }
            RightLabel { rightEdge: 139; topY: 250; text: qsTr("Streaming:") }
            Popup {
                anchors.left: parent.left; anchors.leftMargin: 145; y: 246; width: 320
                items: [
                    { text: qsTr("High Quality (AAC 256 kbps)"), value: "aac256" },
                    { text: qsTr("Lossless (ALAC up to 24-bit/48 kHz)"), value: "lossless" },
                    { text: qsTr("Hi-Res Lossless (ALAC up to 24-bit/192 kHz)"), value: "hires" },
                ]
                current: Prefs.losslessStreaming
                onChosen: (v) => Prefs.losslessStreaming = v
            }
            RightLabel { rightEdge: 139; topY: 282; text: qsTr("Download:"); opacity: 0.45 }
            Popup {
                objectName: "musicLosslessDownloadPop"
                anchors.left: parent.left; anchors.leftMargin: 145; y: 278; width: 320
                enabled: false // Unavailable: no cloud/store music download backend
                opacity: 0.45
                items: [
                    { text: qsTr("Not available"), value: "none" },
                ]
                current: "none"
            }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 143; y: 318; text: qsTr("Spatial Audio"); font.weight: 600; opacity: 0.45 }
            RightLabel { rightEdge: 139; topY: 348; text: qsTr("Dolby Atmos:"); opacity: 0.45 }
            Popup {
                objectName: "musicDolbyAtmosPop"
                anchors.left: parent.left; anchors.leftMargin: 145; y: 344; width: 140
                enabled: false // Unavailable: no spatial audio / Dolby Atmos decoder
                opacity: 0.45
                items: [
                    { text: qsTr("Off"), value: "off" },
                ]
                current: "off"
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 295; y: 349
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available")
            }

            Rectangle { x: 0; y: 391.5; width: parent.width; height: 1; color: settings.sepColor }
            HelpCircle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 405
                helpTitle: qsTr("Playback Settings")
                helpBody: qsTr("Adjust Crossfade Songs, Sound Enhancer, Sound Check loudness normalization, and Audio Quality settings for local playback.")
            }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 98; y: 405; width: 66; text: qsTr("Cancel"); onClicked: settings.close() }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 20; y: 405; width: 66; text: qsTr("OK"); primary: true; onClicked: settings.close() }
        }
    }

    // Tab 3: Files (794x360 pt, measured from MAPreferences.storyboardc Files nib)
    Component {
        id: files
        Item {
            implicitHeight: 360

            RightLabel { rightEdge: 148; topY: 14; text: qsTr("Media Location:") }
            Label13 {
                anchors.left: parent.left; anchors.leftMargin: 162; y: 66
                text: Prefs.mediaLocation
                color: settings.colors.label.secondary
            }

            FlatButton {
                anchors.left: parent.left; anchors.leftMargin: 154; y: 144; width: 81
                text: qsTr("Change…")
                onClicked: App.chooseMediaFolder(settings, Prefs.mediaLocation)
            }
            Connections {
                target: App
                function onMediaFolderChosen(displayPath, absPath) {
                    if (displayPath) Prefs.mediaLocation = displayPath;
                    if (absPath) Library.setMediaLocation(absPath);
                }
            }
            FlatButton {
                anchors.left: parent.left; anchors.leftMargin: 243; y: 144; width: 81
                text: qsTr("Reset")
                onClicked: {
                    Prefs.mediaLocation = "~/Music/Media";
                    Library.setMediaLocation(Prefs.mediaLocation);
                }
            }

            Check {
                objectName: "musicKeepOrganizedCheck"
                anchors.left: parent.left; anchors.leftMargin: 154; y: 176
                text: qsTr("Keep Media folder organized")
                checked: false
                enabled: false // Unavailable: Music scans existing folders in place without reorganizing files
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 172; y: 200; width: 584
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available. Music scans your Media folder in place without moving or renaming files.")
            }
            Check {
                objectName: "musicCopyToMediaCheck"
                anchors.left: parent.left; anchors.leftMargin: 154; y: 236
                text: qsTr("Copy files to Media folder when adding to library")
                checked: false
                enabled: false // Unavailable: Music indexes tracks in place without copying files
            }
            FlatButton {
                objectName: "musicImportSettingsBtn"
                anchors.left: parent.left; anchors.leftMargin: 154; y: 260; width: 128
                text: qsTr("Import Settings…")
                enabled: false // Unavailable: no CD ripping or audio transcoding backend
                onClicked: importSheet.open(Prefs.importEncoder, Prefs.importQuality, Prefs.importErrorCorrection)
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 292; y: 265
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available")
            }

            Rectangle { x: 0; y: 299.5; width: parent.width; height: 1; color: settings.sepColor }
            HelpCircle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 313
                helpTitle: qsTr("Music Files Settings")
                helpBody: qsTr("Choose where your Music Media folder lives, whether Music keeps imported tracks organized, and configure import encoding options.")
            }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 98; y: 313; width: 66; text: qsTr("Cancel"); onClicked: settings.close() }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 20; y: 313; width: 66; text: qsTr("OK"); primary: true; onClicked: settings.close() }
        }
    }

    // Tab 4: Advanced (882x403 pt, measured from MAPreferences.storyboardc Advanced nib)
    Component {
        id: advanced
        Item {
            implicitHeight: 403

            RightLabel { rightEdge: 154; topY: 20; text: qsTr("Library:") }
            Check {
                objectName: "musicAddDeletePlaylistCheck"
                anchors.left: parent.left; anchors.leftMargin: 160; y: 20
                text: qsTr("Add & Delete Playlist Songs")
                checked: false
                enabled: false // Unavailable: local playlists always reference tracks already in the library
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 43; width: 664
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available. Local playlists reference tracks already in your library.")
            }
            Check {
                objectName: "musicAddDeleteFavoriteCheck"
                anchors.left: parent.left; anchors.leftMargin: 160; y: 66
                text: qsTr("Add & Delete Favorite Songs")
                checked: false
                enabled: false // Unavailable: local favorites always reference tracks already in the library
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 89; width: 664
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available. Local favorites reference tracks already in your library.")
            }
            Check {
                objectName: "musicAutoArtworkCheck"
                anchors.left: parent.left; anchors.leftMargin: 160; y: 124
                text: qsTr("Automatically update artwork for imported songs")
                checked: false
                enabled: false // Unavailable: no online artwork lookup backend
            }
            Caption11 {
                anchors.left: parent.left; anchors.leftMargin: 180; y: 147; width: 484
                horizontalAlignment: Text.AlignLeft
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available. Music reads embedded and local folder artwork.")
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 167.5; height: 1; color: settings.sepColor }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 180; y: 180; width: 256; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("No remotes paired with this computer:") }
            FlatButton {
                id: forgetRemotesBtn
                anchors.left: parent.left; anchors.leftMargin: 443.5; y: 175; width: Math.max(139, implicitWidth)
                enabled: false // Unavailable: no paired remote devices backend
                text: qsTr("Forget All Remotes")
                onClicked: {}
            }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 180; y: 209; width: 256; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("Reset all dialog warnings:") }
            FlatButton {
                id: resetMusicWarnBtn
                anchors.left: parent.left; anchors.leftMargin: 443.5; y: 205; width: Math.max(139, implicitWidth)
                enabled: false // Unavailable: no suppressed Music dialog warnings
                text: qsTr("Reset Warnings")
                onClicked: {}
            }

            Label13 { anchors.left: parent.left; anchors.leftMargin: 180; y: 240; width: 256; horizontalAlignment: Text.AlignLeft; elide: Text.ElideRight; text: qsTr("Reset Music Store cache:") }
            FlatButton {
                id: resetMusicCacheBtn
                anchors.left: parent.left; anchors.leftMargin: 443.5; y: 236; width: Math.max(139, implicitWidth)
                property bool done: false
                text: done ? qsTr("Library Rescanned") : qsTr("Reset Cache")
                onClicked: { Library.rescan(); done = true; resetMusicCacheTimer.restart(); }
                Timer { id: resetMusicCacheTimer; interval: 2200; onTriggered: resetMusicCacheBtn.done = false }
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 266.5; height: 1; color: settings.sepColor }

            RightLabel { rightEdge: 154; topY: 275; text: qsTr("Window:") }
            Check {
                objectName: "musicMiniPlayerTopCheck"
                anchors.left: parent.left; anchors.leftMargin: 160; y: 275
                text: qsTr("Keep MiniPlayer on top of all other windows")
                checked: Prefs.keepMiniPlayerOnTop
                onToggled: Prefs.keepMiniPlayerOnTop = !Prefs.keepMiniPlayerOnTop
            }
            Check {
                anchors.left: parent.left; anchors.leftMargin: 160; y: 298
                text: qsTr("Keep video playback on top of all other windows")
                checked: Prefs.keepVideoOnTop
                onToggled: Prefs.keepVideoOnTop = !Prefs.keepVideoOnTop
            }

            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 320.5; height: 1; color: settings.sepColor }

            Check {
                id: animArtCheck
                objectName: "musicAnimatedArtCheck"
                anchors.left: parent.left; anchors.leftMargin: 160; y: 323
                text: qsTr("Animated Art")
                checked: false
                enabled: false // Unavailable: no animated album-artwork playback backend
            }
            Caption11 {
                anchors.left: animArtCheck.right; anchors.leftMargin: 10; y: 325
                color: settings.colors.label.secondary
                opacity: 0.65
                text: qsTr("Not available")
            }

            Rectangle { x: 0; y: 342.5; width: parent.width; height: 1; color: settings.sepColor }
            HelpCircle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 356
                helpTitle: qsTr("Advanced Music Settings")
                helpBody: qsTr("Control MiniPlayer and video floating window behavior, animated artwork, and dialog warnings.")
            }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 98; y: 356; width: 66; text: qsTr("Cancel"); onClicked: settings.close() }
            FlatButton { anchors.right: parent.right; anchors.rightMargin: 20; y: 356; width: 66; text: qsTr("OK"); primary: true; onClicked: settings.close() }
        }
    }

    function loadEncoderPrefs() {
        try {
            const p = JSON.parse(Prefs.encoderSettingsJson || "{}");
            return (p && typeof p === "object" && !Array.isArray(p)) ? p : {};
        } catch (e) {
            return {};
        }
    }
    function saveEncoderPrefs(kind, cfg) {
        const all = loadEncoderPrefs();
        all[kind] = cfg;
        Prefs.encoderSettingsJson = JSON.stringify(all);
    }

    ImportSettingsSheet {
        id: importSheet
        visible: false
        onSaved: (enc, qual, err) => {
            Prefs.importEncoder = enc;
            Prefs.importQuality = qual;
            Prefs.importErrorCorrection = err;
        }
        onCustomRequested: (kind) => {
            const all = settings.loadEncoderPrefs();
            if (kind === "mp3") {
                const cur = all.mp3 || {};
                if (cur.bitRate) settingsMp3Sheet.bitRate = cur.bitRate;
                if (typeof cur.useVbr === "boolean") settingsMp3Sheet.useVbr = cur.useVbr;
                if (cur.sampleRate) settingsMp3Sheet.sampleRate = cur.sampleRate;
                if (cur.channels) settingsMp3Sheet.channels = cur.channels;
                if (cur.stereoMode) settingsMp3Sheet.stereoMode = cur.stereoMode;
                if (typeof cur.smartEncoding === "boolean") settingsMp3Sheet.smartEncoding = cur.smartEncoding;
                if (typeof cur.filterLow === "boolean") settingsMp3Sheet.filterLow = cur.filterLow;
                settingsMp3Sheet.open((cfg) => {
                    settings.saveEncoderPrefs("mp3", cfg);
                    importSheet.quality = "Custom (" + cfg.bitRate + (cfg.useVbr ? ", VBR" : "") + ")";
                });
            } else if (kind === "pcm") {
                const cur = all.pcm || {};
                if (cur.sampleRate) settingsPcmSheet.sampleRate = cur.sampleRate;
                if (cur.sampleSize) settingsPcmSheet.sampleSize = cur.sampleSize;
                if (cur.channels) settingsPcmSheet.channels = cur.channels;
                settingsPcmSheet.open((cfg) => {
                    settings.saveEncoderPrefs("pcm", cfg);
                    importSheet.quality = "Custom (" + cfg.sampleRate + ", " + cfg.sampleSize + ", " + cfg.channels + ")";
                });
            } else {
                const cur = all.aac || {};
                if (cur.bitRate) settingsAacSheet.bitRate = cur.bitRate;
                if (cur.sampleRate) settingsAacSheet.sampleRate = cur.sampleRate;
                if (cur.channels) settingsAacSheet.channels = cur.channels;
                if (typeof cur.useVbr === "boolean") settingsAacSheet.useVbr = cur.useVbr;
                if (typeof cur.useHe === "boolean") settingsAacSheet.useHe = cur.useHe;
                if (typeof cur.optimizeVoice === "boolean") settingsAacSheet.optimizeVoice = cur.optimizeVoice;
                settingsAacSheet.open((cfg) => {
                    settings.saveEncoderPrefs("aac", cfg);
                    importSheet.quality = "Custom (" + cfg.bitRate + (cfg.useVbr ? ", VBR" : "") + ")";
                });
            }
        }
    }

    AacEncoderSheet { id: settingsAacSheet; visible: false }
    Mp3EncoderSheet { id: settingsMp3Sheet; visible: false }
    PcmEncoderSheet { id: settingsPcmSheet; visible: false }
}
