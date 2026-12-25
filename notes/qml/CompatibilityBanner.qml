import QtQuick
import Ambrosia

// Note editor compatibility banner, pixel-matched to macOS 27.3 Notes'
// ICMNoteEditorCompatibilityBannerView.nib (639×15 pt).
Rectangle {
    id: banner

    property bool dark: Theme.dark
    property bool matchNib: false
    property string message: "This note is not supported on some of your devices. Learn more..."
    signal learnMoreClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color textInk: dark ? "#fbfbfb" : "#050505"

    implicitWidth: 639
    implicitHeight: 15
    width: implicitWidth
    height: implicitHeight
    color: ground

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -0.5
        y: 1.0
        height: 15
        text: banner.message
        color: banner.textInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: banner.learnMoreClicked()
        }
    }
}
