import QtQuick
import Ambrosia

// Screen Saver Photo Slideshow Media Browser sheet, pixel-matched to macOS 27.3
// ScreenSaver.framework MediaBrowserPanel.nib (597×388 pt).
Rectangle {
    id: root

    implicitWidth: 597
    implicitHeight: 388
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal cancelClicked()
    signal chooseClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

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
