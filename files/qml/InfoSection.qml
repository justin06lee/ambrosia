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
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            name: "disclosure"
            size: 12
            rotation: section.open ? 90 : 0
            color: Theme.dark ? "#a6a5a5" : "#8b8b8b"
            Behavior on rotation { NumberAnimation { duration: Theme.reduceMotion ? 0 : 120 } }
        }
        Label {
            x: 22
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
