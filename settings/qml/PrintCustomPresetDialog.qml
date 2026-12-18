// macOS 26 Print Panel Save Custom Preset sheet (PMNewPresetWindow-win-463x198).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 463
    implicitHeight: 192

    property bool isDark: Theme.dark
    property string presetName: ""
    property int scopeIndex: 0
    property int typeIndex: 0
    signal cancelClicked()
    signal okClicked(string name, int scope, int presetType)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 24
        width: 101
        text: "Preset Name:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 109
        y: 19
        width: 335
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.presetName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            clip: true
            onTextEdited: root.presetName = text
        }
    }

    Text {
        x: 0
        y: 52.5
        width: 101
        text: "Available For:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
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
                       ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                       : (root.isDark ? "#343434" : "#dedede")

                Rectangle {
                    visible: root.scopeIndex === index
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.isDark ? "#e1e1e1" : "#202020"
                }
            }

            Text {
                x: 22; y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: root.isDark ? "#dddddd" : "#262626"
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
        y: 94.5
        width: 101
        text: "Type:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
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
                       ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                       : (root.isDark ? "#343434" : "#dedede")

                Rectangle {
                    visible: root.typeIndex === index
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.isDark ? "#e1e1e1" : "#202020"
                }
            }

            Text {
                x: 22; y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: root.isDark ? "#dddddd" : "#262626"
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
        color: cMa.pressed ? (root.isDark ? "#3c3c3c" : "#d6d6d6") : (root.isDark ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { id: cMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 377; y: 148; width: 66; height: 24; radius: 6
        color: okMa.pressed ? (root.isDark ? "#3c3c3c" : "#d6d6d6") : (root.isDark ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked(root.presetName, root.scopeIndex, root.typeIndex)
        }
    }
}
