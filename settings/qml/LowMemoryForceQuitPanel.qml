// macOS 27.3 Golden Gate Low Memory Force Quit Applications panel (LowMemoryPanel-win-392x426).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 392
    implicitHeight: 426

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Your system has run out of\napplication memory."
    property string subtitle: "To avoid problems with your computer, quit any\napplications you are not using."
    property var runningApps: []
    property int selectedIndex: -1
    signal resumeRequested()
    signal forceQuitRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 92; y: 19; width: 280
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 92; y: 58; width: 280
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        lineHeight: 13
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Running applications well
    Rectangle {
        x: 20; y: 100; width: 352; height: 266
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.runningApps
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 28
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof parent.modelData === "string" ? parent.modelData : (parent.modelData.name || "")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.selectedIndex === parent.index ? "#ffffff" : (root.dark ? "#fbfbfb" : "#050505")
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = parent.index
                }
            }
        }
    }

    // Capsule Resume button
    Rectangle {
        x: 185; y: 382; width: 91.5; height: 28; radius: 14
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Resume"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resumeRequested()
        }
    }

    // Capsule Force Quit button
    Rectangle {
        x: 284.5; y: 382; width: 91.5; height: 28; radius: 14
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Force Quit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forceQuitRequested(root.selectedIndex)
        }
    }
}
