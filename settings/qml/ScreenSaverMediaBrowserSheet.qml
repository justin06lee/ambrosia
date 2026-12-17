import QtQuick
import Ambrosia

// Screen Saver Photo Slideshow Media Browser sheet, pixel-matched to macOS 26
// ScreenSaver.framework MediaBrowserPanel.nib (597×388 pt).
Rectangle {
    id: root

    implicitWidth: 597
    implicitHeight: 388
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal cancelClicked()
    signal chooseClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"

    Text {
        x: 23; y: 20; width: 320; height: 16
        text: "Choose a set of photos to use for the slideshow:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Media browser host container (20,54 557×270)
    Item {
        id: browserSlot
        x: 20; y: 54; width: 557; height: 270
    }

    // Cancel (424,344 70.5×24) & Choose (506.5,344 70.5×24)
    Rectangle {
        x: 424; y: 344; width: 70.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 506.5; y: 344; width: 70.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Choose"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.chooseClicked() }
    }
}
