import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKLeaderboardMetadataView_OSX.nib (433x59).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 59
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string rankText: "#0"
    property string titleText: "Label"
    property string subtitleText: "Multiline Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0; y: 0; width: 46; height: 40
        text: root.rankText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 34
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 139; y: 0; width: 270; height: 26
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 22
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 139; y: 31; width: 270; height: 16
        text: root.subtitleText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
