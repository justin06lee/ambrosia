// GameCenterChallengeHeaderRow.qml — macOS 27.3 Game Center Challenge List section header
// Nib: GameCenterUI.framework/GKChallengeListViewSectionHeader_OSX.nib (320x31)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string leftLabel: "Active Challenges"
    property string rightLabel: "Score"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 0; y: 7.5; width: 250
        text: root.matchNib ? "Left Label" : root.leftLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }

    Text {
        x: 257.5; y: 7.5; width: 62.5
        horizontalAlignment: Text.AlignRight
        text: root.matchNib ? "Left Label" : root.rightLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }
}
