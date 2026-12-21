// macOS 27.3 iCloud Recovery Key sheet (CDPRecoveryKeySheet-win-540x396).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 540
    implicitHeight: 396
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string headingText: ""
    property string recoveryKey: ""
    signal printClicked()
    signal cancelled()
    signal continued()

    Text {
        visible: root.headingText.length > 0
        x: 92
        y: 28
        width: 428
        wrapMode: Text.WordWrap
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.recoveryKey.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: 170
        text: root.recoveryKey
        font.family: Theme.monoFont
        font.pixelSize: 16
        font.weight: Font.Medium
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    component SheetBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 352
        height: 24
        radius: 6
        color: btnMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    SheetBtn { x: 92;    width: 63;   label: "Print..."; onClicked: root.printClicked() }
    SheetBtn { x: 363.5; width: 66;   label: "Cancel";   onClicked: root.cancelled() }
    SheetBtn { x: 441.5; width: 78.5; label: "Continue"; onClicked: root.continued() }
}
