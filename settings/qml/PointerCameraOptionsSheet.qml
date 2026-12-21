// macOS 27.3 Golden Gate System Settings Accessibility Pointer Camera Options sheet — pixel-matched to
// AccessibilitySettingsExtension PointerControl-win-416x279 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 416
    implicitHeight: 279
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    default property alias content: contentSlot.data

    signal cameraOptionsRequested()
    signal cancelRequested()
    signal okRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Item {
        id: contentSlot
        x: 20
        y: 20
        width: parent.width - 40
        height: 200
    }

    Rectangle {
        x: 20
        y: 235
        width: 132.5
        height: 24
        radius: 6
        color: camMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Camera Options..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: camMa
            anchors.fill: parent
            onClicked: root.cameraOptionsRequested()
        }
    }

    Rectangle {
        x: 252
        y: 235
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 330
        y: 235
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okRequested()
        }
    }
}
