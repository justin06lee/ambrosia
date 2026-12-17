import QtQuick
import Ambrosia

// Shared macOS Shared Server banner for Open/Save panels, pixel-matched to macOS 26
// AppKit.framework NSNavSharedServerBannerView.nib (452×26 pt).
Rectangle {
    id: root

    implicitWidth: 452
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusText: ""
    property bool actionsEnabled: false

    signal shareScreenClicked()
    signal connectAsClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: actionsEnabled
        ? (Theme.dark ? "#303030" : "#e3e3e3")
        : (Theme.dark ? "#262626" : "#ececec")
    readonly property color btnInk: actionsEnabled
        ? (Theme.dark ? "#e6e6e6" : "#222222")
        : (Theme.dark ? "#767676" : "#9c9c9c")

    Text {
        x: 10; y: 5.5; width: 226; height: 15
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 243.5; y: 3; width: 99; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Share Screen…"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.actionsEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.shareScreenClicked()
        }
    }

    Rectangle {
        x: 354.5; y: 3; width: 89.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Connect As…"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.actionsEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.connectAsClicked()
        }
    }
}
