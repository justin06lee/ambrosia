import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 249
    implicitHeight: 87
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property string queryText: ""
    signal cancelRequested()
    signal searchRequested(string queryText)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 19; y: 24.5
        text: "Search:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // Input field (65, 19, 165x24, r=6)
    Rectangle {
        x: 65; y: 19; width: 165; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.queryText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.queryText = text
            onAccepted: root.searchRequested(root.queryText)
        }
    }

    // Cancel button (101, 55, 60x20, r=5)
    Rectangle {
        x: 101; y: 55; width: 60; height: 20; radius: 5
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelRequested()
        }
    }

    // OK button (169, 55, 60x20, r=5)
    Rectangle {
        x: 169; y: 55; width: 60; height: 20; radius: 5
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.searchRequested(root.queryText)
        }
    }
}
