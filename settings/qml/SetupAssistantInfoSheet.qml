// macOS 27.3 Setup Assistant Info sheet (Setup Assistant.app/MacBuddyInfoSheet, 528x296).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 528
    implicitHeight: 296
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string infoText: ""
    signal accepted()

    Text {
        visible: root.infoText.length > 0
        x: 24
        y: 24
        width: 480
        wrapMode: Text.WordWrap
        text: root.infoText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // OK button: x=438..508 (w=70), y=252..276 (h=24), r=6
    Rectangle {
        x: 438
        y: 252
        width: 70
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
