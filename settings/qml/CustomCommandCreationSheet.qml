// macOS 26 Voice Control Custom Command Creation sheet (CommandCreationPanel-win-323x326).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 323
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    signal cancelled()
    signal saved()

    component SheetBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 282
        width: 70
        height: 24
        radius: 6
        color: btnMa.pressed
            ? (root.dark ? "#424242" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    SheetBtn { x: 151; label: "Cancel"; onClicked: root.cancelled() }
    SheetBtn { x: 233; label: "Save";   onClicked: root.saved() }
}
