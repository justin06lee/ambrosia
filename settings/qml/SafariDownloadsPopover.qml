import QtQuick
import Ambrosia

// Safari Downloads popover (DownloadsPopoverView, 320x307).
// Pixel-matched against macOS 27.3 Safari.framework (DownloadsPopoverView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 307
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var downloads: []

    signal clearClicked()
    signal itemActivated(int index)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 122.5
        y: 12
        width: 75
        horizontalAlignment: Text.AlignHCenter
        text: "Downloads"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 256
        y: 8
        width: 56
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Clear"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.clearClicked() }
    }

    ListView {
        x: 0
        y: 36
        width: 320
        height: 271
        clip: true
        model: root.downloads
        delegate: Item {
            required property int index
            required property var modelData
            width: ListView.view.width
            height: 44
            Text {
                x: 14
                width: parent.width - 28
                anchors.verticalCenter: parent.verticalCenter
                text: String(modelData)
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
                elide: Text.ElideMiddle
            }
            MouseArea { anchors.fill: parent; onClicked: root.itemActivated(index) }
        }
    }
}
