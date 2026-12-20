// macOS 27.3 Hide My Email AutoFill suggestion cell — pixel-matched to
// HideMyEmailCreationAutoFillCellView-view-368x48 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 368
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string titleText: "Hide My Email…"
    property string subtitleText: "Create a unique, random address that forwards to your inbox."

    signal activated()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color subtitleColor: dark ? "#c8c8c8" : "#555555"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 40
        y: 8
        width: 324
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 40
        y: 26
        width: 324
        height: 14
        text: root.subtitleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.subtitleColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.activated()
    }
}
