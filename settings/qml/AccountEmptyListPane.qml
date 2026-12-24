import QtQuick
import Ambrosia

// macOS 27.3 Accounts Empty List Pane — pixel-matched to ACUIAccountsTableViewController-view-236x394 (236x394pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string emptyText: "No accounts"

    width: 236
    height: 394
    implicitWidth: 236
    implicitHeight: 394
    color: dark ? "#1e1e1e" : "#ffffff"
    border.width: 1
    border.color: dark ? "#414040" : "#eaeaea"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 187.5
        text: root.emptyText
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.variableAxes: ({ "opsz": 16 })
        renderType: Text.NativeRendering
        color: root.dark ? "#d9d9d9" : "#515151"
    }
}
