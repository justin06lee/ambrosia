import QtQuick
import Ambrosia

// AirDrop "Search for an Older Mac" popover, pixel-matched to
// macOS 27.3 Finder's AirDropLegacyModePopoverView.nib (261×119 pt).
Rectangle {
    id: root

    implicitWidth: 261
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "To share with someone using iOS, ask them to open Control Center and turn on AirDrop. On a Mac, ask them to go to AirDrop in the Finder"
    property string buttonTitle: "Search for an Older Mac"
    property bool buttonEnabled: true

    signal searchClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: buttonEnabled
        ? (dark ? "#353333" : "#ebebeb")
        : (dark ? "#2d2b2b" : "#f5f5f5")
    readonly property color btnInk: buttonEnabled
        ? (dark ? "#e0e0e0" : "#242424")
        : (dark ? "#6e6d6d" : "#bcbcbc")

    Text {
        x: 16; y: 15; width: root.width - 32
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        x: 45; y: 81; width: 171; height: 24; radius: 7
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
