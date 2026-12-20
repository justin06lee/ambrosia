import QtQuick
import Ambrosia

// Note editor compatibility banner, pixel-matched to macOS 27.3 Notes'
// ICMNoteEditorCompatibilityBannerView.nib (639×15 pt).
Rectangle {
    id: banner

    property bool matchNib: false
    property string message: "This note is not supported on some of your devices. Learn more..."
    signal learnMoreClicked()

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color textInk: Theme.dark ? "#fbfbfb" : "#050505"

    width: 639
    height: 15
    color: ground

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        height: 15
        text: banner.message
        color: banner.textInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: banner.learnMoreClicked()
        }
    }
}
