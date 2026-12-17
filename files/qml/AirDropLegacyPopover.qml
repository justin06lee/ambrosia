import QtQuick
import Ambrosia

// AirDrop "Don't see who you're looking for?" popover, pixel-matched to
// macOS 26 Finder's AirDropLegacyModePopoverView.nib (208×77 pt).
Rectangle {
    id: root

    implicitWidth: 208
    implicitHeight: 77
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Don't see who you're looking for?"
    property string buttonTitle: "Search for an Older Mac"
    property bool buttonEnabled: false

    signal searchClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: buttonEnabled
        ? (Theme.dark ? "#303030" : "#e3e3e3")
        : (Theme.dark ? "#262626" : "#ececec")
    readonly property color btnInk: buttonEnabled
        ? (Theme.dark ? "#dfdfdf" : "#232323")
        : (Theme.dark ? "#5c5c5c" : "#afafaf")

    Text {
        x: 12; y: 14; width: root.width - 24; height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    Rectangle {
        x: 18.5; y: 39; width: 171; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.buttonTitle
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.buttonEnabled
            cursorShape: root.buttonEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.searchClicked()
        }
    }
}
