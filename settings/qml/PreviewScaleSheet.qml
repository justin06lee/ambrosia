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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 27; y: 24.5
        text: "Scale:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            clip: true
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.confirmRequested(root.scaleValue)
        }
    }
}
