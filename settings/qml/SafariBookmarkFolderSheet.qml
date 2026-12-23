import QtQuick
import Ambrosia

// Safari Choose Bookmark Folder sheet (BookmarkChooser, 485x348).
// Pixel-matched against macOS 27.3 Safari.framework (BookmarkChooser.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 485
    implicitHeight: 348
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var collections: []
    property int selectedCollection: -1
    property var folders: []
    property int selectedFolder: -1

    signal cancelled()
    signal chooseClicked(int collectionIndex, int folderIndex)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color paneFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color sepOverPane: dark ? "#404040" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 18
        y: 20
        width: 449
        text: "Choose a folder:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 0
        y: 43.5
        width: 485
        height: 1
        color: root.sepColor
    }

    // Left collection pane (0, 45, 172x258)
    Rectangle {
        x: 0
        y: 45
        width: 172
        height: 258
        color: root.paneFill

        ListView {
            anchors.fill: parent
            clip: true
            model: root.collections
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedCollection === index ? Theme.accent.bg : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedCollection === index ? "#ffffff" : root.labelText
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedCollection = index }
            }
        }
    }

    // Right folder outline pane (173, 45, 312x258)
    Rectangle {
        x: 173
        y: 45
        width: 312
        height: 258
        color: root.paneFill

        ListView {
            anchors.fill: parent
            clip: true
            model: root.folders
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedFolder === index ? Theme.accent.bg : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedFolder === index ? "#ffffff" : root.labelText
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedFolder = index }
            }
        }
    }

    Rectangle {
        x: 0
        y: 302.5
        width: 485
        height: 0.5
        color: root.sepOverPane
    }
    Rectangle {
        x: 0
        y: 303
        width: 485
        height: 0.5
        color: root.sepColor
    }

    Rectangle {
        x: 328
        y: 314
        width: 70.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 404.5
        y: 314
        width: 70.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Choose"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.chooseClicked(root.selectedCollection, root.selectedFolder) }
    }
}
