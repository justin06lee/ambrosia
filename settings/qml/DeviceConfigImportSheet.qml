// DeviceConfigImportSheet — AirPort selective configuration import sheet (macOS 27.3 AUSelectiveImport.nib 525×342).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 525
    implicitHeight: 342
    width: 525
    height: 342
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool fullDeviceConfig: true

    signal cancelled()
    signal accepted(bool fullConfig)

    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkboxLabelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color checkboxFillChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkboxFillUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonInk: dark ? "#e0e0e0" : "#242424"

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
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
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
