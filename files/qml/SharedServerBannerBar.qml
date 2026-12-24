import QtQuick
import Ambrosia

// AppKit Shared Server Status Banner Bar (AppKit.framework/NSNavSharedServerBannerView.nib, 452x26).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 452
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string statusText: "Connecting..."
    property bool shareScreenEnabled: false
    property bool connectAsEnabled: false

    signal shareScreenClicked()
    signal connectAsClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#d2d2d2" : "#3a3a3a"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textDisabled: dk ? "#6a6969" : "#b8b8b8"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color ctrlDisabled: dk ? "#2d2b2b" : "#f5f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 10
        y: 5.5
        width: 225
        height: 15
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 12 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Share Screen... button (243.5, 3, 99x20, r=5)
    Rectangle {
        x: 243.5
        y: 3
        width: 99
        height: 20
        radius: 5
        color: !root.shareScreenEnabled ? root.ctrlDisabled : (ssMa.pressed ? root.ctrlPressed : root.ctrlFill)

        Text {
            anchors.centerIn: parent
            text: "Share Screen..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.shareScreenEnabled ? root.textControl : root.textDisabled
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ssMa
            anchors.fill: parent
            enabled: root.shareScreenEnabled
            cursorShape: root.shareScreenEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.shareScreenClicked()
        }
    }

    // Connect As... button (354.5, 3, 89.5x20, r=5)
    Rectangle {
        x: 354.5
        y: 3
        width: 89.5
        height: 20
        radius: 5
        color: !root.connectAsEnabled ? root.ctrlDisabled : (caMa.pressed ? root.ctrlPressed : root.ctrlFill)

        Text {
            anchors.centerIn: parent
            text: "Connect As..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.connectAsEnabled ? root.textControl : root.textDisabled
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: caMa
            anchors.fill: parent
            enabled: root.connectAsEnabled
            cursorShape: root.connectAsEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.connectAsClicked()
        }
    }
}
