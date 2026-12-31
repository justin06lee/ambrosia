import QtQuick
import Ambrosia
import Settings

// A row that opens a page (General's About, Date & Time…): the page's icon,
// its name and a chevron. A page we haven't built opens its KDE module.
Item {
    id: row

    required property var settings
    required property var pane

    width: parent ? parent.width : Look.boxWidth
    height: Look.navRow
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: row.pane.name
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            row.settings.choose(row.pane.id);
            event.accepted = true;
        }
    }
    Rectangle {
        visible: row.activeFocus && row.focusReason === Qt.TabFocusReason
        anchors.fill: parent
        anchors.margins: 2
        radius: 6
        color: "transparent"
        border.width: 2
        border.color: Look.focusRing
    }

    PaneIcon {
        anchors.left: parent.left
        anchors.leftMargin: Look.navIconX
        anchors.verticalCenter: parent.verticalCenter
        size: 23
        glyph: row.pane.glyph
        tint: row.pane.tint
    }
    Label {
        anchors.left: parent.left
        anchors.leftMargin: Look.navLabelX
        anchors.right: chevron.left
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        text: row.pane.name
        elide: Text.ElideRight
    }
    Glyph {
        id: chevron
        anchors.right: parent.right
        anchors.rightMargin: Look.chevronRight - 3
        anchors.verticalCenter: parent.verticalCenter
        name: "chevronRight"
        size: 14.5
        color: Look.dark ? "#686767" : "#bfbfbf"
        transform: Scale { origin.x: 7.25; xScale: row.LayoutMirroring.enabled ? -1 : 1 }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: row.settings.choose(row.pane.id)
    }
}
