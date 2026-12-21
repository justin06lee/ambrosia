// MediaClipCollectionTile.qml — macOS 27.3 Golden Gate QuickTime / Media asset clip collection tile
// Nib: QuickTime Player.app / MGAssetCollectionViewItem.nib (180x215)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 180
    implicitHeight: 215
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string clipTitle: "Clip #1"
    property string clipSubtitle: "3/1/12, 2:28 PM (00:13.50)"
    property bool selected: false
    signal clicked()

    color: dark ? "#242222" : "#ffffff"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1
        y: 184
        text: root.clipTitle
        color: root.dark ? "#d2d2d2" : "#404040"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1
        y: 201.5
        text: root.clipSubtitle
        color: root.dark ? "#d2d2d2" : "#404040"
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
