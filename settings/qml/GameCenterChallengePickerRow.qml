import QtQuick
import Ambrosia 1.0

// Game Center Challenge Player Picker row — macOS 27.3 Golden Gate
// GameCenterUI.framework/GKChallengePlayerPickerCell_OSX.nib (320x50).
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 50

    property bool dark: Theme.dark
    property bool matchNib: false
    property string playerName: "Name Label"
    property string playerStatus: "Status Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 98
        y: 10.5
        width: 204
        height: 15
        text: root.playerName
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 98
        y: 25.5
        width: 204
        height: 14
        text: root.playerStatus
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
