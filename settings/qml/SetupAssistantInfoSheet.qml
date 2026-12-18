// macOS 26 Setup Assistant Info sheet (MacBuddyInfoSheet-win-528x296).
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
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // OK button: x=438..508 (w=70), y=252..276 (h=24), r=6
    Rectangle {
        x: 438
        y: 252
        width: 70
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
