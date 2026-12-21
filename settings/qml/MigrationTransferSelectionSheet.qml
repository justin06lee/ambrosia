// macOS 27.3 Golden Gate Migration Assistant Select Documents & Data transfer sheet.
// Pixel-matched against macOS 27.3 Setup Assistant.app/MigrationCustomizeEditView.nib (395×385 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 395
    implicitHeight: 385
    width: implicitWidth
    height: implicitHeight

    signal cancelled()
    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 14
        text: "Select documents and data to transfer:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    // Documents tree list well (x:20 y:50 w:355 h:271)
    Rectangle {
        x: 20
        y: 50
        width: 355
        height: 271
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Cancel button (x:223 y:341 w:70 h:24)
    Rectangle {
        x: 223
        y: 341
        width: 70
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.btnFill

        Text { anchors.centerIn: parent; text: "Cancel"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelArea; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // OK button (x:305 y:341 w:70 h:24)
    Rectangle {
        x: 305
        y: 341
        width: 70
        height: 24
        radius: 6
        color: okArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.btnFill

        Text { anchors.centerIn: parent; text: "OK"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: okArea; anchors.fill: parent; onClicked: root.accepted() }
    }
}
