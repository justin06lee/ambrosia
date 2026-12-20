// PrintNewPresetSheet.qml — Save Current Settings as Preset sheet for Print dialog
// Reference: macOS 27.3 PMNewPresetWindow-win-463x192 (opaque 463x192)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 463
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string presetName: ""
    property int availability: 0 // 0 = Only this printer, 1 = All printers
    property int presetType: 0   // 0 = Custom Preset, 1 = Print Job Preset

    signal cancelled()
    signal accepted(string name, int availability, int presetType)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#ffffff" : "#000000"
    readonly property color radioTextColor: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color radioOnBg: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color radioDotColor: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color radioOffBg: dark ? "#403f3f" : "#ebebeb"
    readonly property color buttonBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component RadioRow: Item {
        property bool checked: false
        property string label: ""
        signal selected()
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: parent.checked ? root.radioOnBg : root.radioOffBg

            Rectangle {
                visible: parent.parent.checked
                width: 6
                height: 6
                radius: 3
                anchors.centerIn: parent
                color: root.radioDotColor
            }
        }

        Text {
            x: 22.5
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioTextColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.selected()
        }
    }

    // Preset Name:
    Text {
        x: 0
        width: 101
        y: 24
        horizontalAlignment: Text.AlignRight
        text: "Preset Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelColor
    }

    Rectangle {
        x: 109
        y: 19
        width: 335
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.presetName
            onTextEdited: root.presetName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
        }
    }

    // Available For:
    Text {
        x: 0
        width: 101
        y: 52
        horizontalAlignment: Text.AlignRight
        text: "Available For:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelColor
    }

    RadioRow {
        x: 110
        y: 52
        width: 150
        checked: root.availability === 0
        label: "Only this printer"
        onSelected: root.availability = 0
    }

    RadioRow {
        x: 110
        y: 70
        width: 150
        checked: root.availability === 1
        label: "All printers"
        onSelected: root.availability = 1
    }

    // Type:
    Text {
        x: 0
        width: 101
        y: 94
        horizontalAlignment: Text.AlignRight
        text: "Type:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelColor
    }

    RadioRow {
        x: 110
        y: 94
        width: 150
        checked: root.presetType === 0
        label: "Custom Preset"
        onSelected: root.presetType = 0
    }

    RadioRow {
        x: 110
        y: 112
        width: 150
        checked: root.presetType === 1
        label: "Print Job Preset"
        onSelected: root.presetType = 1
    }

    // Cancel / OK buttons
    Rectangle {
        x: 299
        y: 148
        width: 66
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 377
        y: 148
        width: 66
        height: 24
        radius: 6
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.presetName, root.availability, root.presetType)
        }
    }
}
