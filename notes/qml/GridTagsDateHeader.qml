import QtQuick
import Ambrosia

// Notes gallery Tags + Date composite section header, pixel-matched to macOS 27.3
// Notes' ICMNoteGridTagsWithDateHeaderView.nib (500×115 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 115
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string tagsHeading: "Do not localize"
    property string dateHeading: "Do not localize"

    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0; y: 10; width: root.width; height: 13
        text: root.tagsHeading
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 0; y: 99; width: root.width; height: 16
        text: root.dateHeading
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
