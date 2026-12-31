import QtQuick
import Ambrosia

// One of Get Info's sections: a rule, then its title with a chevron (a
// click on either opens or closes it), then what it holds while open.
Column {
    id: section

    property string title
    property bool open: true
    property real topPad: 6
    property real bottomPad: 8.5
    default property alias content: body.data

    Rectangle {
        width: section.width
        height: 1
        color: Finder.infoRule
    }
    Item {
        width: section.width
        height: 19
        Glyph {
            anchors.left: parent.left
            anchors.leftMargin: section.open ? 7.5 : 8.25
            anchors.verticalCenter: parent.verticalCenter
            name: "disclosure"
            size: 13.5
            weight: 2.8
            rotation: section.open ? 90 : (section.LayoutMirroring.enabled ? 180 : 0)
            color: Theme.dark ? "#8c8b8b" : "#787878"
            Behavior on rotation { NumberAnimation { duration: Theme.reduceMotion ? 0 : 120 } }
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            font.pixelSize: 11
            font.weight: 400
            color: Theme.dark ? "#ffffff" : "#000000"
            text: section.title
        }
        TapHandler { onTapped: section.open = !section.open }
    }
    Column {
        id: body
        visible: section.open
        width: section.width
        topPadding: section.topPad
        bottomPadding: section.bottomPad
    }
}
