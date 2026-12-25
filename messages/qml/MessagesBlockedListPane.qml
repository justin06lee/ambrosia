import QtQuick
import Ambrosia

// Messages.app Blocked Addresses pane (CKiMessagePrivacyView, 340x339).
// Pixel-matched against macOS 27.3 Messages.app (CKiMessagePrivacyView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 340
    implicitHeight: 339
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var blockedAddresses: []
    property int selectedIndex: -1

    signal addClicked()
    signal removeClicked(int index)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color segFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color segGlyph: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 10
        y: 20.5
        width: 320
        text: "Enter iMessage addresses to block in the list below:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Rectangle {
        x: 10
        y: 44
        width: 320
        height: 250
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.blockedAddresses
            delegate: Rectangle {
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                    color: index === root.selectedIndex ? "#ffffff" : root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Rounded + | - segmented control (10, 306, 48x24)
    Rectangle {
        x: 10
        y: 306
        width: 48
        height: 24
        radius: 7
        color: root.segFill

        // Plus glyph (16.5..27.5, 312.5..323.5 -> local 6.5..17.5, 6.5..17.5)
        Rectangle {
            x: 6.5
            y: 11
            width: 11
            height: 2
            radius: 1
            color: root.segGlyph
        }
        Rectangle {
            x: 11
            y: 6.5
            width: 2
            height: 11
            radius: 1
            color: root.segGlyph
        }

        // Center divider (34, 311, 1x14 -> local 24, 5, 1x14)
        Rectangle {
            x: 24
            y: 5
            width: 1
            height: 14
            color: root.segDivider
        }

        // Minus glyph (40.5..51.5, 317..319 -> local 30.5..41.5, 11..13)
        Rectangle {
            x: 30.5
            y: 11
            width: 11
            height: 2
            radius: 1
            color: root.segGlyph
        }

        MouseArea {
            x: 0; y: 0; width: 24; height: 24
            onClicked: root.addClicked()
        }
        MouseArea {
            x: 24; y: 0; width: 24; height: 24
            onClicked: root.removeClicked(root.selectedIndex)
        }
    }
}
