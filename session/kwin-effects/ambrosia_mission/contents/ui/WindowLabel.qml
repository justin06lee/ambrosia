import QtQuick
import Ambrosia

// A window's name under it in Mission Control: its app's icon and its title
// on a capsule.
Item {
    id: label
    LayoutMirroring.enabled: Qt.locale().name.startsWith("ar")
    LayoutMirroring.childrenInherit: true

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
        color: Theme.reduceTransparency
            ? (Theme.dark ? "#242322" : "#f7f7f7")
            : (Theme.dark ? Qt.rgba(0.16, 0.15, 0.15, 0.84) : Qt.rgba(0.98, 0.98, 0.98, 0.88))
        border.width: 1
        border.color: Theme.increaseContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? "#43403e" : "#18000000")
    }

    Loader {
        anchors.left: parent.left
        anchors.leftMargin: label.pad
        anchors.verticalCenter: parent.verticalCenter
        width: label.iconSize
        height: label.iconSize
        sourceComponent: label.icon
    }

    Label {
        id: title
        anchors.left: parent.left
        anchors.leftMargin: label.pad + label.iconSize + Theme.space.s2
        anchors.right: parent.right
        anchors.rightMargin: label.pad
        height: label.height
        horizontalAlignment: Text.AlignLeft
        text: label.text
        style: Theme.text.callout
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
}
