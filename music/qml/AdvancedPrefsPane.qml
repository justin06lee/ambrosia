import QtQuick
import Ambrosia

// Music Settings ▸ Advanced pane, pixel-matched to macOS 27.3 Music's
// MAPreferences.storyboardc Advanced tab (603×473 pt).
Rectangle {
    id: root

    implicitWidth: 603
    implicitHeight: 473
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool matchNib: false
    color: root.dark ? "#242222" : "#ffffff"

    property bool addDeletePlaylistSongs: true
    property bool addDeleteFavoriteSongs: true
    property bool updateArtwork: true
    property bool keepMiniPlayerOnTop: false
    property bool keepVideoOnTop: false
    property bool animatedArt: false

    signal forgetRemotesClicked()
    signal resetWarningsClicked()
    signal resetCacheClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelInk: root.dark ? "#e3e3e3" : "#343434"
    readonly property color sepColor: root.dark ? "#474646" : "#eaeaea"
    readonly property color checkedFill: root.matchNib
        ? (root.dark ? "#4c4b4b" : "#e2e2e2")
        : (root.dark ? "#0d7eff" : "#0078fb")
    readonly property color checkTick: root.matchNib
        ? (root.dark ? "#e5e5e5" : "#262626")
        : "#ffffff"
    readonly property color uncheckedFill: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: root.dark ? "#e5e5e5" : "#262626"

    component PrefCheckbox: Item {
        property bool checked: false
        property string label: ""
        signal clicked()
        height: 16
        width: 340

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 5
            color: parent.checked ? root.checkedFill : root.uncheckedFill

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = tick;
                    ctx.lineWidth = 2.0;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.checkLabelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    component ActionButton: Rectangle {
        property string label: ""
        property bool primary: false
        signal clicked()
        height: 24; radius: 7
        color: (primary && !root.matchNib) ? "#007bff" : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: parent.label
            color: (parent.primary && !root.matchNib) ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Section 1: Library
    Text {
        x: 18; y: 20.5; width: 133.5; height: 16
        text: "Library:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    PrefCheckbox {
        x: 160; y: 20; width: 220
        checked: root.addDeletePlaylistSongs
        label: "Add & Delete Playlist Songs"
        onClicked: root.addDeletePlaylistSongs = !root.addDeletePlaylistSongs
    }
    Text {
        x: 182; y: 43.5; width: 380; height: 42
        text: "Songs added to playlists you create will also be added to your library. Deleting songs from your library will also remove them from those playlists."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    PrefCheckbox {
        x: 160; y: 92; width: 220
        checked: root.addDeleteFavoriteSongs
        label: "Add & Delete Favorite Songs"
        onClicked: root.addDeleteFavoriteSongs = !root.addDeleteFavoriteSongs
    }
    Text {
        x: 182; y: 115.5; width: 380; height: 28
        text: "Songs you favorite will also be added to your library. Deleting songs from your library will also remove them from your favorites."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    PrefCheckbox {
        x: 160; y: 150; width: 340
        checked: root.updateArtwork
        label: "Automatically update artwork for imported songs"
        onClicked: root.updateArtwork = !root.updateArtwork
    }
    Text {
        x: 182; y: 173.5; width: 380; height: 28
        text: "This allows Music to update artwork and metadata for songs you imported into your Library."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14
    }

    // Divider 1 (y=207.5)
    Rectangle { x: 20; y: 207.5; width: root.width - 40; height: 1; color: root.sepColor }

    // Section 2: Reset / Remotes buttons
    Text { x: 182; y: 220.5; width: 252; height: 16; text: "This Mac is not paired with any remotes:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    ActionButton { x: 443.5; y: 215; width: 139; label: "Forget All Remotes"; onClicked: root.forgetRemotesClicked() }

    Text { x: 182; y: 249.5; width: 252; height: 16; text: "Reset all dialog warnings:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    ActionButton { x: 443.5; y: 245; width: 139; label: "Reset Warnings"; onClicked: root.resetWarningsClicked() }

    Text { x: 182; y: 280.5; width: 252; height: 16; text: "Reset Music Store cache:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    ActionButton { x: 443.5; y: 276; width: 139; label: "Reset Cache"; onClicked: root.resetCacheClicked() }

    // Divider 2 (y=306.5)
    Rectangle { x: 20; y: 306.5; width: root.width - 40; height: 1; color: root.sepColor }

    // Section 3: Window
    Text {
        x: 18; y: 315.5; width: 133.5; height: 16
        text: "Window:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    PrefCheckbox {
        x: 160; y: 315; width: 320
        checked: root.keepMiniPlayerOnTop
        label: "Keep MiniPlayer on top of all other windows"
        onClicked: root.keepMiniPlayerOnTop = !root.keepMiniPlayerOnTop
    }
    PrefCheckbox {
        x: 160; y: 338; width: 340
        checked: root.keepVideoOnTop
        label: "Keep video playback on top of all other windows"
        onClicked: root.keepVideoOnTop = !root.keepVideoOnTop
    }

    // Divider 3 (y=360.5)
    Rectangle { x: 20; y: 360.5; width: root.width - 40; height: 1; color: root.sepColor }

    // Section 4: Accessibility
    Text {
        x: 18; y: 369.5; width: 133.5; height: 16
        text: "Accessibility:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    PrefCheckbox {
        x: 160; y: 369; width: 160
        checked: root.animatedArt
        label: "Animated Art"
        onClicked: root.animatedArt = !root.animatedArt
    }

    // Footer divider (full width, y=412.5)
    Rectangle { x: 0; y: 412.5; width: root.width; height: 1; color: root.sepColor }

    // Help (?) circle button (x=20, y=426, 24×24, r=12)
    Rectangle {
        x: 20; y: 426; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    ActionButton { x: 439; y: 426; width: 66; label: "Cancel"; onClicked: root.cancelled() }
    ActionButton { x: 517; y: 426; width: 66; label: "OK"; primary: true; onClicked: root.accepted() }
}
