// macOS 27.3 Preview custom scale factor sheet (PVScalePanel-win-184x100).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 184
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string scaleText: ""
    signal cancelled()
    signal accepted(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 28; y: 24.5; width: 32
        text: "Scale:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 67; y: 19; width: 98; height: 24; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.scaleText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.QtRendering
            onTextEdited: root.scaleText = text
        }
    }

    Rectangle {
        x: 20; y: 56; width: 66; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 98; y: 56; width: 66; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.scaleText)
        }
    }
}
