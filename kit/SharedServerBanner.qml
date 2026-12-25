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
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: ""
    property bool actionsEnabled: false

    signal shareScreenClicked()
    signal connectAsClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: actionsEnabled
        ? (dark ? "#3b3a3a" : "#efefef")
        : (dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color btnInk: actionsEnabled
        ? (dark ? "#e5e5e5" : "#262626")
        : (dark ? "#6d6d6d" : "#c3c3c3")
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Text {
        x: 10; y: 5.5; width: 226; height: 15
        text: root.statusText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        id: shareBtn
        x: 243.5; y: 3; width: 99; height: 20; radius: 6
        color: root.btnFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: root.actionsEnabled
        Accessible.role: Accessible.Button
        Accessible.name: "Share Screen"
        Keys.onSpacePressed: event => { if (root.actionsEnabled) { root.shareScreenClicked(); event.accepted = true; } }
        Keys.onReturnPressed: event => { if (root.actionsEnabled) { root.shareScreenClicked(); event.accepted = true; } }
        Keys.onEnterPressed: event => { if (root.actionsEnabled) { root.shareScreenClicked(); event.accepted = true; } }
        Rectangle { visible: shareBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: shareBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Share Screen..."
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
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
        id: connectBtn
        x: 354.5; y: 3; width: 89.5; height: 20; radius: 6
        color: root.btnFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: root.actionsEnabled
        Accessible.role: Accessible.Button
        Accessible.name: "Connect As"
        Keys.onSpacePressed: event => { if (root.actionsEnabled) { root.connectAsClicked(); event.accepted = true; } }
        Keys.onReturnPressed: event => { if (root.actionsEnabled) { root.connectAsClicked(); event.accepted = true; } }
        Keys.onEnterPressed: event => { if (root.actionsEnabled) { root.connectAsClicked(); event.accepted = true; } }
        Rectangle { visible: connectBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: connectBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Connect As..."
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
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
