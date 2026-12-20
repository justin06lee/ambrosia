// macOS 27.3 Print Panel Save Custom Preset sheet (PMNewPresetWindow-win-463x192).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 463
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string presetName: ""
    property int scopeIndex: 0
    property int typeIndex: 0
    signal cancelClicked()
    signal okClicked(string name, int scope, int presetType)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0
        y: 24
        width: 102
        text: "Preset Name:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 109
        y: 19
        width: 335
        height: 26
        radius: 6.5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.presetName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            clip: true
            onTextEdited: root.presetName = text
        }
    }

    Text {
        x: 0
        y: 52
        width: 102
        text: "Available For:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Repeater {
        model: [
            { yPos: 52, label: "Only this printer" },
            { yPos: 70, label: "All printers" }
        ]

        Item {
            required property var modelData
            required property int index
            x: 110
            y: modelData.yPos
            width: 160
            height: 16

            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 8
                color: root.scopeIndex === index
                       ? (root.dark ? "#4c4b4b" : "#e2e2e2")
                       : (root.dark ? "#403f3f" : "#ebebeb")

                Rectangle {
                    visible: root.scopeIndex === index
                    anchors.centerIn: parent
                    width: 6; height: 6; radius: 3
                    color: root.dark ? "#e7e7e7" : "#2c2c2c"
                }
            }

            Text {
                x: 22; y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: root.dark ? "#e5e5e5" : "#2c2c2c"
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.scopeIndex = index
            }
        }
    }

    Text {
        x: 0
        y: 94
        width: 102
        text: "Type:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Repeater {
        model: [
            { yPos: 94,  label: "Custom Preset" },
            { yPos: 112, label: "Print Job Preset" }
        ]

        Item {
            required property var modelData
            required property int index
            x: 110
            y: modelData.yPos
            width: 160
            height: 16

            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 8
                color: root.typeIndex === index
                       ? (root.dark ? "#4c4b4b" : "#e2e2e2")
                       : (root.dark ? "#403f3f" : "#ebebeb")

                Rectangle {
                    visible: root.typeIndex === index
                    anchors.centerIn: parent
                    width: 6; height: 6; radius: 3
                    color: root.dark ? "#e7e7e7" : "#2c2c2c"
                }
            }

            Text {
                x: 22; y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: root.dark ? "#e5e5e5" : "#2c2c2c"
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.typeIndex = index
            }
        }
    }

    Rectangle {
        x: 299; y: 148; width: 66; height: 24; radius: 6
        color: cMa.pressed ? (root.dark ? "#4a4949" : "#dcdcdc") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#2c2c2c"
            renderType: Text.QtRendering
        }
        MouseArea { id: cMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 377; y: 148; width: 66; height: 24; radius: 6
        color: okMa.pressed ? (root.dark ? "#4a4949" : "#dcdcdc") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#2c2c2c"
            renderType: Text.QtRendering
        }
        MouseArea {
            id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked(root.presetName, root.scopeIndex, root.typeIndex)
        }
    }
}
