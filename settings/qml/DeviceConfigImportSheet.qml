// DeviceConfigImportSheet — AirPort selective configuration import sheet (macOS 26 AUSelectiveImport-win-525x342).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 525
    implicitHeight: 342
    width: 525
    height: 342
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool fullDeviceConfig: true

    signal cancelled()
    signal accepted(bool fullConfig)

    readonly property color primaryInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color checkboxLabelInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color checkboxFillChecked: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkboxFillUnchecked: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color buttonFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color buttonInk: Theme.dark ? "#dfdfdf" : "#232323"

    // Header instruction
    Text {
        x: 93
        y: 20
        width: 412
        height: 16
        text: "Import a full device configuration or import only certain settings."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    // Full device configuration checkbox
    Item {
        x: 93
        y: 69
        width: 412
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.fullDeviceConfig ? root.checkboxFillChecked : root.checkboxFillUnchecked

            Canvas {
                id: checkCanvas
                anchors.fill: parent
                visible: root.fullDeviceConfig
                property bool darkMode: Theme.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.4)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Full device configuration"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkboxLabelInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.fullDeviceConfig = !root.fullDeviceConfig
        }
    }

    // Bold 2-line overwrite warning
    Text {
        x: 93
        y: 258
        width: 360
        text: "Warning: Importing these settings may overwrite the current settings."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Cancel button
    Rectangle {
        x: 361
        y: 298
        width: 66
        height: 24
        radius: 6
        color: root.buttonFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 439
        y: 298
        width: 66
        height: 24
        radius: 6
        color: root.buttonFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.fullDeviceConfig)
        }
    }
}
