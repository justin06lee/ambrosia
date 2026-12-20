import QtQuick
import Ambrosia

// Shared macOS Shared Server banner for Open/Save panels, pixel-matched to macOS 27.3
// AppKit.framework NSNavSharedServerBannerView.nib (452×26 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 452
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string statusText: ""
    property bool actionsEnabled: false

    signal shareScreenClicked()
    signal connectAsClicked()

    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color btnFill: actionsEnabled
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color btnInk: actionsEnabled
        ? (Theme.dark ? "#e6e6e5" : "#262626")
        : (Theme.dark ? "#7a7979" : "#b4b4b4")

    Text {
        x: 10; y: 5.5; width: 226; height: 15
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 243.5; y: 3; width: 99; height: 20; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Share Screen..."
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.actionsEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.shareScreenClicked()
        }
    }

    Rectangle {
        x: 354.5; y: 3; width: 89.5; height: 20; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Connect As..."
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.actionsEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.connectAsClicked()
        }
    }
}
