// macOS 26 Preview custom scale factor sheet (PVScalePanel-win-184x100).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 184
    implicitHeight: 100

    property bool isDark: Theme.dark
    property string scaleText: ""
    signal cancelled()
    signal accepted(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 28; y: 24.5; width: 32
        text: "Scale:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 67; y: 19; width: 98; height: 24; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.scaleText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e1e1e1" : "#212121"
            renderType: Text.QtRendering
            onTextEdited: root.scaleText = text
        }
    }

    Rectangle {
        x: 20; y: 56; width: 66; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.scaleText)
        }
    }
}
