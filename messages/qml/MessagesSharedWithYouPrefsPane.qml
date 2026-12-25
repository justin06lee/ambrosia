import QtQuick
import Ambrosia

// Messages.app Shared with You Preferences pane (CKPrefsSharedWithYou, 859x476).
// Pixel-matched against macOS 27.3 Messages.app (CKPrefsSharedWithYou.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 859
    implicitHeight: 476
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool automaticSharing: true
    property var apps: []

    signal toggleSharingClicked()
    signal helpClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"

    Text {
        x: 30
        y: 30.5
        text: root.automaticSharing ? "Automatic Sharing: ON" : "Automatic Sharing: OFF"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Rectangle {
        x: 744
        y: 26
        width: 85
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -1
            anchors.verticalCenterOffset: 0.5
            text: root.automaticSharing ? "Turn Off..." : "Turn On..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.automaticSharing = !root.automaticSharing;
                root.toggleSharingClicked();
            }
        }
    }

    Text {
        x: 30
        y: 54.5
        width: 460
        text: "Content shared in Messages can automatically appear in selected apps.\nWhen turned off, content that you pin will still appear in apps."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Rectangle {
        x: 30
        y: 106
        width: 799
        height: 314
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.apps
            delegate: Item {
                width: ListView.view.width
                height: 28
                Text {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                    color: root.labelText
                }
            }
        }
    }

    Rectangle {
        x: 817
        y: 432
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
