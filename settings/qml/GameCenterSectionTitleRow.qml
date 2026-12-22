import QtQuick
import Ambrosia 1.0

// Game Center Section Title Header Row — macOS 27.3 Golden Gate
// GameCenterUI.framework/GKSectionHeaderView.nib (515x34).
Item {
    id: root
    implicitWidth: 515
    implicitHeight: 34

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Left Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12
        y: 13
        width: 400
        height: 15
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
