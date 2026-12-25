import QtQuick
import Ambrosia

// AirDrop "Search for an Older Mac" popover, pixel-matched to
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
    property bool buttonEnabled: true

    signal searchClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: buttonEnabled
        ? (dark ? "#3b3a3a" : "#efefef")
        : (dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color btnInk: buttonEnabled
        ? (dark ? "#e5e5e5" : "#262626")
        : (dark ? "#6d6d6d" : "#c3c3c3")

    Text {
        x: 10; y: 13; width: root.width - 20; height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        x: (root.width - 171) / 2; y: 39; width: 171; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -0.5
            anchors.verticalCenterOffset: 0.5
            text: root.buttonTitle
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.buttonEnabled
            cursorShape: root.buttonEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.searchClicked()
        }
    }
}
