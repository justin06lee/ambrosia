import QtQuick
import Ambrosia

// macOS 27.3 Folder Actions Setup — Choose a Script to Attach sheet (MainMenu.nib, 332×380)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var scripts: []
    property int selectedIndex: -1

    signal scriptSelected(int index)
    signal canceled()
    signal attachClicked(int index)

    implicitWidth: 332
    implicitHeight: 380
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 20.5
        text: qsTr("Choose a Script to Attach:")
        color: root.dark ? "#e5e5e5" : "#222222"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    // Script list box (20, 44, 292×272)
    Rectangle {
        x: 20
        y: 44
        width: 292
        height: 272
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.scripts
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex
                    ? (root.dk ? "#0a58ca" : "#0064e1")
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.scriptSelected(index)
                    }
                }
            }
        }
    }

    // Cancel button (170.5, 336, 66×24, r=6)
    Rectangle {
        x: 170.5
        y: 336
        width: 66
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dark ? "#e5e5e5" : "#222222"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Attach button (248.5, 336, 63.5×24, r=6)
    Rectangle {
        x: 248.5
        y: 336
        width: 63.5
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Attach")
            color: root.dark ? "#e5e5e5" : "#222222"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.attachClicked(root.selectedIndex)
        }
    }
}
