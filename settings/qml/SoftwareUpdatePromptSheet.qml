import QtQuick
import Ambrosia

// Software Update Predicate Install Prompt Sheet (SUAppPredicateModeWindow.nib, 480x151).
// Pixel-matched against macOS 27.3 Golden Gate Software Update.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 151
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool hostedInSheet: false
    property bool matchNib: false

    property string heading: matchNib ? "<<title>>" : qsTr("Software Update")
    property string detailText: matchNib ? "Multiline Label" : ""
    property string notNowLabel: qsTr("Not Now")
    property string installLabel: qsTr("Install")

    signal helpRequested()
    signal deferred()
    signal installClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.deferred()
    }

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left update emblem host (matches nib NSImageView at 20, 20, 64x64)
    Item {
        id: badgeHost
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 20
        width: 64
        height: 64
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 112
        y: 20
        width: 348
        height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 112
        y: 56
        width: 348
        height: 31
        text: root.detailText
        font.family: Theme.uiFont
        font.pixelSize: 9
        font.variableAxes: ({ opsz: 9 })
        color: root.textPrimary
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 107
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 295
        y: 107
        width: 76.5
        height: 24
        radius: 6
        color: notNowMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.notNowLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: notNowMa
            anchors.fill: parent
            onClicked: root.deferred()
        }
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 383.5
        y: 107
        width: 76.5
        height: 24
        radius: 6
        color: instMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.installLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: instMa
            anchors.fill: parent
            onClicked: root.installClicked()
        }
    }
}
