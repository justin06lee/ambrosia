// macOS 27.3 Golden Gate Music Equalizer Presets sheet — pixel-matched to
// EQPresets.nib (358x290) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 358
    implicitHeight: 290
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var presets: []
    property int selectedIndex: -1

    signal renameRequested(int index)
    signal deleteRequested(int index)
    signal doneClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Preset scroll list box
    Rectangle {
        x: 20
        y: 20
        width: 215.5
        height: 250
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.presets
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 20
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 6
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#fafafa" : "#060606")
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Rename... button
    Rectangle {
        x: 254.5
        y: 20
        width: 83.5
        height: 24
        radius: 6
        color: renameMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Rename..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: renameMa
            anchors.fill: parent
            onClicked: root.renameRequested(root.selectedIndex)
        }
    }

    // Delete button
    Rectangle {
        x: 254.5
        y: 56
        width: 83.5
        height: 24
        radius: 6
        color: deleteMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Delete"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: deleteMa
            anchors.fill: parent
            onClicked: root.deleteRequested(root.selectedIndex)
        }
    }

    // Done button
    Rectangle {
        x: 254.5
        y: 246
        width: 83.5
        height: 24
        radius: 6
        color: doneMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
