// macOS 26 Printer Info General tab pane (PrinterInfo-General_t0i0-500x332).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 332

    property bool isDark: Theme.dark
    property string printerName: ""
    property string printerLocation: ""
    property string printerModel: ""
    property string deviceName: ""
    property string driverVersion: ""

    signal fieldEdited(string fieldName, string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    component InfoRow: Item {
        id: rowItem
        property string label: ""
        property string value: ""
        property bool editable: false
        property bool showDivider: true
        signal valueEdited(string next)

        x: 20
        width: 460
        height: 33

        Text {
            x: 0.5
            y: 9.5
            text: rowItem.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering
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
            color: root.isDark ? "#fbfbfb" : "#000000"
            selectByMouse: true
            clip: true
            renderType: Text.QtRendering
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
            color: root.isDark ? "#9e9e9e" : "#6b6b6b"
            renderType: Text.QtRendering
        }

        Rectangle {
            visible: rowItem.showDivider
            x: 0
            y: 32.5
            width: parent.width
            height: 1
            color: root.isDark ? "#424242" : "#eaeaea"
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
