// macOS 27.3 Accessibility App Action table cell — pixel-matched to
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
    property alias dark: root.dk
    property string appName: "Name"

    signal chooseRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 22.5
        text: "App:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 87.5
        y: 22.5
        width: root.width - 100
        text: root.appName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: chooseBtn
        x: 72
        y: 59
        width: 80.5
        height: 24
        radius: 6
        color: chooseMa.pressed
            ? (root.dk ? "#4a4949" : "#dcdcdc")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Choose..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: chooseMa
            anchors.fill: parent
            onClicked: root.chooseRequested()
        }
    }
}
