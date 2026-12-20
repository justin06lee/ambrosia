// macOS 27.3 Golden Gate Photos Choose Library sheet (IPXLibraryChooser-view-444x433).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 444
    implicitHeight: 433

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var libraries: []
    property int selectedIndex: -1
    signal otherLibraryClicked()
    signal createNewClicked()
    signal chooseLibraryClicked(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 24
        y: 21.5
        text: "Choose Library"
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 46.5
        width: 444
        text: "Choose a photo library from the list, find another library on your computer, or create\na new library."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 0
        y: 84
        width: 444
        height: 167
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#414040" : "#eaeaea"

        // Column header texts
        Text {
            x: 11.5
            y: 7.5
            text: "Library Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.dark ? "#ffffff" : "#262626"
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 251
            y: 7.5
            width: 1
            height: 15
            color: root.dark ? "#414141" : "#e5e5e5"
        }

        Text {
            x: 257.5
            y: 7.5
            text: "Last Modified"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.dark ? "#ffffff" : "#262626"
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 363
            y: 7.5
            width: 1
            height: 15
            color: root.dark ? "#414141" : "#e5e5e5"
        }

        // Header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dark ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: "#343434"
        }

        ListView {
            x: 1
            y: 29.5
            width: parent.width - 2
            height: parent.height - 30.5
            clip: true
            model: root.libraries
            delegate: Rectangle {
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex
                    ? "#0064e1"
                    : "transparent"

                Text {
                    x: 10.5
                    width: 234
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.name || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#fafafa" : "#060606")
                    renderType: Text.QtRendering
                }

                Text {
                    x: 256.5
                    width: 100
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.modified || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#a0a0a0" : "#555555")
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Rectangle {
        x: 0
        y: 285
        width: 114
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Other Library..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.otherLibraryClicked()
        }
    }

    Rectangle {
        x: 339.5
        y: 285
        width: 104.5
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Create New..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.createNewClicked()
        }
    }

    Rectangle {
        x: 164
        y: 383
        width: 116
        height: 24
        radius: 6
        color: root.selectedIndex >= 0
            ? (root.dark ? "#3b3a3a" : "#efefef")
            : (root.dark ? "#302f2f" : "#f7f7f7")

        Text {
            anchors.centerIn: parent
            text: "Choose Library"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.selectedIndex >= 0
                ? (root.dark ? "#ffffff" : "#000000")
                : (root.dark ? "#686767" : "#b8b8b8")
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.selectedIndex >= 0
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.chooseLibraryClicked(root.selectedIndex)
        }
    }
}
