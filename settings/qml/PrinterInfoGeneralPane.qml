// macOS 27.3 Printer Info General tab pane (PrinterInfo-General_t0i0-500x332).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 332

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string printerName: ""
    property string printerLocation: ""
    property string printerModel: ""
    property string deviceName: ""
    property string driverVersion: ""

    signal fieldEdited(string fieldName, string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component InfoRow: Item {
        id: rowItem
        property string label: ""
        property string value: ""
        property bool editable: false
        property bool showDivider: true
        property bool insetDivider: true
        signal valueEdited(string next)

        x: 20
        width: 460
        height: 33

        Text {
            x: 0
            y: 9.5
            text: rowItem.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        TextInput {
            visible: rowItem.editable
            x: 130
            y: 9.5
            width: 326
            height: 18
            horizontalAlignment: TextInput.AlignRight
            text: rowItem.value
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: rowItem.valueEdited(text)
        }

        Text {
            visible: !rowItem.editable
            x: 130
            y: 9.5
            width: 326
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            text: rowItem.value
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#9e9e9e" : "#6b6b6b"
            renderType: Text.NativeRendering
        }

        Rectangle {
            visible: rowItem.showDivider
            x: rowItem.insetDivider ? 0 : -8
            y: 32.5
            width: rowItem.insetDivider ? 460 : 476
            height: 1
            color: root.dark ? "#3f3d3d" : "#eaeaea"
        }
    }

    InfoRow {
        y: 11
        label: "Name"
        value: root.printerName
        editable: true
        onValueEdited: function(next) {
            root.printerName = next
            root.fieldEdited("name", next)
        }
    }

    InfoRow {
        y: 44
        label: "Location"
        value: root.printerLocation
        editable: true
        onValueEdited: function(next) {
            root.printerLocation = next
            root.fieldEdited("location", next)
        }
    }

    InfoRow {
        y: 77
        label: "Model"
        value: root.printerModel
        editable: false
        insetDivider: true
    }

    InfoRow {
        y: 110
        label: "Device Name"
        value: root.deviceName
        editable: false
    }

    InfoRow {
        y: 143
        label: "Driver Version"
        value: root.driverVersion
        editable: false
        showDivider: false
    }
}
