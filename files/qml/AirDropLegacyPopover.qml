import QtQuick
import Ambrosia

// AirDrop "Don't see who you're looking for?" popover, pixel-matched to
// macOS 27.3 Finder's AirDropLegacyModePopoverView.nib (208×77 pt).
Rectangle {
    id: root

    implicitWidth: 208
    implicitHeight: 77
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Don't see who you're looking for?"
    property string buttonTitle: "Search for an Older Mac"
    property bool buttonEnabled: false

    signal searchClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: buttonEnabled
        ? (dark ? "#3b3a3a" : "#efefef")
        : (dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color btnInk: buttonEnabled
        ? (dark ? "#e5e5e5" : "#262626")
        : (dark ? "#767575" : "#b8b8b8")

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
        x: 18.5; y: 39; width: 171; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.buttonTitle
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.buttonEnabled
            cursorShape: root.buttonEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.searchClicked()
        }
    }
}
