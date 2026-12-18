// MediaClipCollectionTile.qml — macOS 26 QuickTime / Media asset clip collection tile
// Nib: QuickTimePlayer / MGAssetCollectionViewItem-view-180x215 (180x215)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 180
    implicitHeight: 215
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string clipTitle: "Clip #1"
    property string clipSubtitle: "3/1/12, 2:28 PM (00:13.50)"
    property bool selected: false
    signal clicked()

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1
        y: 184
        text: root.clipTitle
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1
        y: 201.5
        text: root.clipSubtitle
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
