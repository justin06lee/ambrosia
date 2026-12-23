import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool addDeletePlaylistSongs: true
    property bool addDeleteFavoriteSongs: true
    property bool autoUpdateArtwork: true
    property bool miniPlayerOnTop: false
    property bool videoOnTop: false
    property bool animatedArt: false
    property string animatedArtCaption: "<<< DO NOT LOCALIZE WILL BE FILLED IN AT RUNTIME >>"

    signal forgetRemotesClicked()
    signal resetWarningsClicked()
    signal resetCacheClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    implicitWidth: 603
    implicitHeight: 473
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: root.dark ? "#474545" : "#dadada"
    readonly property color textPrimary: root.dark ? "#fafafa" : "#060606"
    readonly property color controlText: root.dark ? "#e3e3e3" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component MusicCheckBox: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 340
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.3);
                    ctx.lineTo(6.7, 11.2);
                    ctx.lineTo(12.0, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: -0.5
            text: label
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggled()
        }
    }

    component MusicPushBtn: Rectangle {
        property string label: ""
        signal clicked()
        radius: 6
        color: ma.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: label
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Section 1: Library
    Text {
        x: 18
        y: 20
        width: 134
        horizontalAlignment: Text.AlignRight
        text: "Library:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MusicCheckBox {
        x: 160
        y: 20
        checked: root.addDeletePlaylistSongs
        label: "Add & Delete Playlist Songs"
        onToggled: root.addDeletePlaylistSongs = !root.addDeletePlaylistSongs
    }

    Text {
        x: 182
        y: 43
        width: 381
        wrapMode: Text.WordWrap
        text: "Songs added to playlists you create will also be added to your library. Deleting songs from your library will also remove them from those playlists."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    MusicCheckBox {
        x: 160
        y: 92
        checked: root.addDeleteFavoriteSongs
        label: "Add & Delete Favorite Songs"
        onToggled: root.addDeleteFavoriteSongs = !root.addDeleteFavoriteSongs
    }

    Text {
        x: 182
        y: 115
        width: 381
        wrapMode: Text.WordWrap
        text: "Songs you favorite will also be added to your library. Deleting songs from your library will also remove them from your favorites."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    MusicCheckBox {
        x: 160
        y: 150
        checked: root.autoUpdateArtwork
        label: "Automatically update artwork for imported songs"
        onToggled: root.autoUpdateArtwork = !root.autoUpdateArtwork
    }

    Text {
        x: 182
        y: 173
        width: 381
        wrapMode: Text.WordWrap
        text: "This allows Music to update artwork and metadata for songs you imported into your Library."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        x: 20
        y: 207.5
        width: 563
        height: 1
        color: root.ruleColor
    }

    // Section 2: Reset / Remotes buttons
    Text {
        x: 182
        y: 220
        text: "This Mac is not paired with any remotes:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MusicPushBtn {
        x: 443.5
        y: 215
        width: 139
        height: 24
        label: "Forget All Remotes"
        onClicked: root.forgetRemotesClicked()
    }

    Text {
        x: 182
        y: 249
        text: "Reset all dialog warnings:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MusicPushBtn {
        x: 443.5
        y: 245
        width: 139
        height: 24
        label: "Reset Warnings"
        onClicked: root.resetWarningsClicked()
    }

    Text {
        x: 182
        y: 280
        text: "Reset Music Store cache:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MusicPushBtn {
        x: 443.5
        y: 276
        width: 139
        height: 24
        label: "Reset Cache"
        onClicked: root.resetCacheClicked()
    }

    Rectangle {
        x: 20
        y: 306.5
        width: 563
        height: 1
        color: root.ruleColor
    }

    // Section 3: Window
    Text {
        x: 18
        y: 315
        width: 134
        horizontalAlignment: Text.AlignRight
        text: "Window:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MusicCheckBox {
        x: 160
        y: 315
        checked: root.miniPlayerOnTop
        label: "Keep MiniPlayer on top of all other windows"
        onToggled: root.miniPlayerOnTop = !root.miniPlayerOnTop
    }

    MusicCheckBox {
        x: 160
        y: 338
        checked: root.videoOnTop
        label: "Keep video playback on top of all other windows"
        onToggled: root.videoOnTop = !root.videoOnTop
    }

    Rectangle {
        x: 20
        y: 360.5
        width: 563
        height: 1
        color: root.ruleColor
    }

    // Section 4: Accessibility
    Text {
        x: 18
        y: 369
        width: 134
        horizontalAlignment: Text.AlignRight
        text: "Accessibility:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MusicCheckBox {
        x: 160
        y: 369
        checked: root.animatedArt
        label: "Animated Art"
        onToggled: root.animatedArt = !root.animatedArt
    }

    Text {
        x: 182
        y: 392
        width: 381
        text: root.animatedArtCaption
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Footer rule & buttons
    Rectangle {
        x: 0
        y: 412.5
        width: root.width
        height: 1
        color: root.ruleColor
    }

    Rectangle {
        x: 20
        y: 426
        width: 24
        height: 24
        radius: 12
        color: hlpMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "?"
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            id: hlpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    MusicPushBtn {
        x: 439
        y: 426
        width: 66
        height: 24
        label: "Cancel"
        onClicked: root.cancelled()
    }

    MusicPushBtn {
        x: 517
        y: 426
        width: 66
        height: 24
        label: "OK"
        onClicked: root.accepted()
    }
}
