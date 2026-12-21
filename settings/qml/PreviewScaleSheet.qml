import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 184
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string scaleValue: ""
    signal cancelRequested()
    signal confirmRequested(string scaleValue)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 27; y: 24.5
        text: "Scale:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // Input field (67, 19, 98x24, r=6)
    Rectangle {
        x: 67; y: 19; width: 98; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.scaleValue
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.scaleValue = text
            onAccepted: root.confirmRequested(root.scaleValue)
        }
    }

    // Cancel button (20, 56, 66x24, r=6)
    Rectangle {
        x: 20; y: 56; width: 66; height: 24; radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelRequested()
        }
    }

    // OK button (98, 56, 66x24, r=6)
    Rectangle {
        x: 98; y: 56; width: 66; height: 24; radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.confirmRequested(root.scaleValue)
        }
    }
}
