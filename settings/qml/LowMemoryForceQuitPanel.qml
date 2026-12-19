// macOS 26 Low Memory Force Quit Applications panel (LowMemoryPanel-win-392x426).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 392
    implicitHeight: 426

    property bool isDark: Theme.dark
    property string heading: "Your system has run out of\napplication memory."
    property string subtitle: "To avoid problems with your computer, quit any\napplications you are not using."
    property var runningApps: []
    property int selectedIndex: -1
    signal resumeRequested()
    signal forceQuitRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 92; y: 20; width: 280
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 1.18
        color: root.isDark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Text {
        x: 92; y: 59; width: 280
        text: root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 10
        lineHeight: 1.22
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    // Running applications well
    Rectangle {
        x: 20; y: 100; width: 352; height: 266
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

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
                color: root.selectedIndex === index ? Theme.accent : "transparent"

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof parent.modelData === "string" ? parent.modelData : (parent.modelData.name || "")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedIndex === parent.index ? "#ffffff" : (root.isDark ? "#dfdfdf" : "#232323")
                    renderType: Text.QtRendering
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Resume"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Force Quit"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forceQuitRequested(root.selectedIndex)
        }
    }
}
