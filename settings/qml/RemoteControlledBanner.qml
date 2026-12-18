// macOS 26 Remote-Controlled Browser automation banner (RemoteControlledBanner-view-693x52).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 693
    implicitHeight: 52
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string messageText: ""
    signal stopClicked()

    Text {
        x: 20
        anchors.verticalCenter: parent.verticalCenter
        width: 590
        elide: Text.ElideRight
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Stop button: x=626.5..679.0 (w=52.5), y=14..38 (h=24), r=6
    Rectangle {
        id: stopBtn
        x: 626.5
        y: 14
        width: 52.5
        height: 24
        radius: 6
        color: stopMa.pressed
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Stop"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: stopMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.stopClicked()
        }
    }
}
