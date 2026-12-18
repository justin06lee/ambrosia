// ScreenSharingTransfersPane.qml — Screen Sharing file transfers list and status footer pane
// Nib: ScreenSharing.framework/SSFileTransferWindow-win-300x276 (300x276)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 276
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: "No Transfers"

    signal clearClicked()

    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color altRowBg: dark ? "#292929" : "#f4f5f5"
    readonly property color barBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color clearBorder: dark ? "#292929" : "#e9e9e9"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color clearText: dark ? "#c9c9c9" : "#444444"

    Rectangle { x: 0; y: 0; width: 300; height: 252; color: root.listBg }

    // Alternating inset rounded rows (53pt height)
    Rectangle { x: 10; y: 62; width: 280; height: 53; radius: 8; color: root.altRowBg }
    Rectangle { x: 10; y: 168; width: 280; height: 53; radius: 8; color: root.altRowBg }

    // Footer bar
    Rectangle { x: 0; y: 252; width: 300; height: 24; color: root.barBg }

    Rectangle {
        x: 7; y: 257; width: 40; height: 16; radius: 4
        color: root.barBg
        border.width: 1; border.color: root.clearBorder
        Text {
            anchors.centerIn: parent
            text: "Clear"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.clearText
        }
        MouseArea { anchors.fill: parent; onClicked: root.clearClicked() }
    }

    Text {
        x: 53; y: 257; width: 169; height: 14
        horizontalAlignment: Text.AlignHCenter
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }
}
