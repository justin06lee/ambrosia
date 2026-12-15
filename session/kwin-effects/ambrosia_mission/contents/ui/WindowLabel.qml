import QtQuick
import Ambrosia

// A window's name under it in Mission Control: its app's icon and its title
// on a capsule.
Item {
    id: label

    property string text
    // Draws the app's icon, filling its parent.
    property Component icon
    // The widest it may be; a longer title is cut short.
    property real maxWidth: 320

    readonly property int pad: Theme.space.s2
    readonly property int iconSize: Theme.size.mission.label - 2 * Theme.space.s1

    implicitHeight: Theme.size.mission.label
    implicitWidth: Math.min(maxWidth, pad + iconSize + Theme.space.s2 + title.implicitWidth + pad + Theme.space.s1)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.17, 0.74) : Qt.rgba(0.98, 0.98, 1.0, 0.82)
        border.width: 0.5
        border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.16)
    }

    Loader {
        x: label.pad
        y: (label.height - height) / 2
        width: label.iconSize
        height: label.iconSize
        sourceComponent: label.icon
    }

    Label {
        id: title
        x: label.pad + label.iconSize + Theme.space.s2
        width: label.width - x - label.pad
        height: label.height
        text: label.text
        style: Theme.text.callout
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
}
