import QtQuick
import Ambrosia
import Settings

// The box a parent pane opens with: its icon, its name and what it holds,
// centred.
Rectangle {
    id: header

    required property var pane

    width: Look.boxWidth
    height: Look.headerHeight
    radius: Look.boxRadius
    color: Look.box

    PaneIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Look.headerIconY
        size: Look.headerIcon
        glyph: header.pane.glyph
        tint: header.pane.tint
    }
    Label {
        id: titleLabel
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.hasArabicScript(text) ? Look.headerTitleY - 3 : Look.headerTitleY
        text: header.pane.name
        style: Theme.text.title1
        font.pixelSize: 23
        font.weight: 700
    }
    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.hasArabicScript(titleLabel.text) ? Look.headerTextY + 3 : Look.headerTextY
        width: Look.headerTextWidth
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: header.pane.description ?? ""
        color: Theme.color.label.secondary
    }
}
