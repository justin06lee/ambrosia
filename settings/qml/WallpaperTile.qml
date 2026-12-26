import QtQuick
import Ambrosia
import Settings

// A wallpaper to choose: its picture, 108.5 × 72, under a caption if it has
// one; chosen, it draws in from a rim. A color's is a circle.
Item {
    id: tile

    property url source
    property url second
    property color color: "black"
    property string name
    property bool caption: false
    property bool dynamic: false // the half-circle badge of one that follows the appearance
    property bool round: false
    property bool chosen: false
    signal clicked()

    readonly property real pictureHeight: round ? 48.5 : 72

    width: round ? 48.5 : 108.5
    height: caption ? 100 : pictureHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: name
    Accessible.checked: chosen
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            tile.clicked();
            event.accepted = true;
        }
    }
    Rectangle {
        visible: tile.activeFocus && tile.focusReason === Qt.TabFocusReason
        x: -2.5; y: -2.5
        width: parent.width + 5
        height: tile.pictureHeight + 5
        radius: tile.round ? width / 2 : Look.tileRadius + 3
        color: "transparent"
        border.width: 2
        border.color: Look.focusRing
    }

    Rectangle {
        visible: tile.chosen
        x: -1
        y: -1
        width: parent.width + 2
        height: tile.pictureHeight + 2
        radius: tile.round ? width / 2 : Look.tileRadius + 1.5
        color: "transparent"
        border.width: 2
        border.color: Look.tileRing
    }
    WallpaperPicture {
        readonly property real inset: tile.chosen ? 2.5 : 0
        x: inset
        y: inset
        width: tile.width - 2 * inset
        height: tile.pictureHeight - 2 * inset
        radius: tile.round ? width / 2 : Math.max(2, Look.tileRadius - inset * 0.6)
        source: tile.source
        second: tile.second
        color: tile.color
    }
    Rectangle {
        visible: tile.dynamic
        x: 7
        y: tile.pictureHeight - 18
        width: 13
        height: 13
        radius: 6.5
        color: "#2e000000"
        Glyph {
            anchors.centerIn: parent
            size: 12
            name: "appearance"
            color: "#e8ffffff"
        }
    }
    Label {
        visible: tile.caption
        anchors.horizontalCenter: parent.horizontalCenter
        y: 75
        text: tile.name
        style: Theme.text.footnote
    }
    MouseArea {
        anchors.fill: parent
        onClicked: tile.clicked()
    }
}
