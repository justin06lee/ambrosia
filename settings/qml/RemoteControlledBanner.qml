// macOS 27.3 Remote-Controlled Browser automation banner (RemoteControlledBanner-view-693x52).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 693
    implicitHeight: 52
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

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
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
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
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Stop"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: stopMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.stopClicked()
        }
    }
}
