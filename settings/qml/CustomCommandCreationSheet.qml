// macOS 27.3 Voice Control Custom Command Creation sheet (CommandCreationPanel.nib 323×326 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 323
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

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

    SheetBtn { x: 151; label: "Cancel"; onClicked: root.cancelled() }
    SheetBtn { x: 233; label: "Save";   onClicked: root.saved() }
}
