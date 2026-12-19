// macOS 26 Accessibility App Action table cell — pixel-matched to
// ACPEActionTableCellViews-view-224x103 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 224
    implicitHeight: 103
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string appName: "Name"

    signal chooseRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 22
        text: "App:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 87.5
        y: 22
        width: root.width - 100
        text: root.appName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#fafafa" : "#060606"
        elide: Text.ElideRight
        renderType: Text.QtRendering
    }

    Rectangle {
        id: chooseBtn
        x: 72
        y: 59
        width: 80.5
        height: 24
        radius: 6
        color: chooseMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Choose..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: chooseMa
            anchors.fill: parent
            onClicked: root.chooseRequested()
        }
    }
}
