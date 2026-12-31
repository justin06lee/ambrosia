import QtQuick
import Ambrosia

// macOS 27.3 Display Connected quick-choice pane (Main-view-486x153, 486×153)
Rectangle {
    id: root

    property bool dark: Theme.dark
    readonly property bool dk: dark

    signal mirrorDisplaysClicked()
    signal extendDesktopClicked()

    implicitWidth: 486
    implicitHeight: 153
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#f6f6f6"

    Text {
        anchors.left: parent.left; anchors.leftMargin: 40
        y: 31.5
        text: qsTr("Display Connected:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 500
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, root.dk)
        renderType: Text.NativeRendering
    }

    // Mirror Displays button (33, 56, 131×24, r=6)
    Rectangle {
        objectName: "displayMirrorBtn"
        anchors.left: parent.left; anchors.leftMargin: 33
        y: 56
        width: 131
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Mirror Displays")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.mirrorDisplaysClicked()
        }
    }

    // Extend Desktop button (33, 89, 136×24, r=6)
    Rectangle {
        objectName: "displayExtendBtn"
        anchors.left: parent.left; anchors.leftMargin: 33
        y: 89
        width: 136
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Extend Desktop")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.extendDesktopClicked()
        }
    }
}
