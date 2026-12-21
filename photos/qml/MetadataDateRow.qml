import QtQuick
import Ambrosia

// Photos Inspector date row with blue "Adjust" action link, pixel-matched to
// macOS 27.3 Photos' IPXMetadataEditorDateViewController.nib (284×19 pt).
Rectangle {
    id: root

    implicitWidth: 284
    implicitHeight: 19
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string dateText: "Taken on October 3, 2013 at 11:48 AM"
    property string actionLabel: "Adjust"

    signal adjustClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color linkInk: dark ? "#419cff" : "#0068da"

    Text {
        x: 11; y: 0; width: 220; height: 14
        text: root.dateText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 237; y: 1; height: 14
        text: root.actionLabel
        color: root.linkInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            anchors.margins: -2
            cursorShape: Qt.PointingHandCursor
            onClicked: root.adjustClicked()
        }
    }
}
