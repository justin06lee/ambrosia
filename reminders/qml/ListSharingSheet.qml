import QtQuick
import Ambrosia

// Reminders shared list "People" sheet, pixel-matched to macOS 27.3's
// TTRMListSharingViewController.storyboardc (450×307 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "People"
    property string subtitle: ""
    property bool showStopSharing: false
    property var participants: []

    signal done()
    signal stopSharing()

    implicitWidth: 450
    implicitHeight: 307
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: dark ? "#9a9a9a" : "#6b6b6b"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 0.5
        y: 10.5
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.subtitle.length > 0
        x: 18
        y: 26
        width: 414
        horizontalAlignment: Text.AlignHCenter
        text: root.subtitle
        color: root.inkSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 0
        y: 50
        width: root.width
        height: 193
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.participants
            delegate: Rectangle {
                width: ListView.view.width
                height: 36
                color: "transparent"

                Text {
                    x: 12
                    y: 4
                    text: modelData.name || ""
                    color: root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: Text.NativeRendering
                }

                Text {
                    x: 12
                    y: 20
                    text: modelData.detail || ""
                    color: root.inkSecondary
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ opsz: 11 })
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Rectangle {
        visible: root.showStopSharing
        x: 20
        y: 263
        width: 102.5
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Stop Sharing"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.stopSharing()
        }
    }

    Rectangle {
        x: 360
        y: 263
        width: 70
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Done"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.done()
        }
    }
}
