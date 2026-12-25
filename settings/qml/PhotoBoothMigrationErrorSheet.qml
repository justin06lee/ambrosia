import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 544
    implicitHeight: 305
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var failedFiles: []
    property int selectedIndex: -1
    signal showInFinderRequested()
    signal accepted()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#353535" : "#dddddd"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 91
        y: 21
        text: "Photo Booth could not update some files"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 91
        y: 48
        text: "The following files were not updated and will not be visible in Photo Booth:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Normal
        renderType: Text.NativeRendering
    }

    // File list box (20, 113, 504x129)
    Rectangle {
        x: 20
        y: 113
        width: 504
        height: 129
        color: root.boxBg
        border.width: 1
        border.color: root.boxBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.failedFiles
            delegate: Rectangle {
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.selectedIndex ? "#ffffff" : root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Show in Finder (314.5, 262, 113.5x24)
    Rectangle {
        x: 314.5; y: 262; width: 113.5; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Show in Finder"
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.showInFinderRequested()
        }
    }

    // OK (440, 262, 84x24)
    Rectangle {
        x: 440; y: 262; width: 84; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
