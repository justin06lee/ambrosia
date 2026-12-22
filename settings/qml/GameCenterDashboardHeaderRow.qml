// GameCenterDashboardHeaderRow.qml — macOS 27.3 Game Center Dashboard inline-action section header
// Nib: GameCenterUI.framework/GKDashboardButtonSectionHeaderView_OSX.nib (782x33)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 782
    implicitHeight: 33
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string title: "Achievements"
    property string actionLabel: "See All"

    signal actionClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color inlineActionColor: dark ? "#5a5a5a" : "#bdbdbd"

    color: bgColor

    Text {
        x: 9; y: 8.5; width: 680
        text: root.matchNib ? "Label" : root.title
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 734; y: 10.5; width: 40
        horizontalAlignment: Text.AlignRight
        text: root.matchNib ? "Inline" : root.actionLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.inlineActionColor
        MouseArea {
            anchors.fill: parent
            onClicked: root.actionClicked()
        }
    }
}
