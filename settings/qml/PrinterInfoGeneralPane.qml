// macOS 27.3 Printer Info General tab pane (PrinterInfo-General_t0i0-500x332).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: embedded ? 182 : 332

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool embedded: false
    property bool canEdit: true
    property string printerName: ""
    property string printerLocation: ""
    property string printerModel: ""
    property string deviceName: ""
    property string driverVersion: ""
    property string fifthLabel: "Driver Version"

    signal fieldEdited(string fieldName, string value)

    Rectangle {
        anchors.fill: parent
        color: root.embedded ? "transparent" : (root.dark ? "#1e1e1e" : "#ffffff")
    }

    component InfoRow: Item {
        id: rowItem
        property string label: ""
        property string value: ""
        property bool editable: false
        property bool showDivider: true
        property bool insetDivider: true
        property string inputObjectName: ""
        signal valueEdited(string next)

        x: root.embedded ? 12 : 20
        width: root.embedded ? Math.max(200, root.width - 24) : 460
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
            objectName: rowItem.inputObjectName
            visible: rowItem.editable
            anchors.left: parent.left; anchors.leftMargin: 130
            y: 9.5
            width: Math.max(120, rowItem.width - 134)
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
            anchors.left: parent.left; anchors.leftMargin: 130
            y: 9.5
            width: Math.max(120, rowItem.width - 134)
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
            width: rowItem.insetDivider ? rowItem.width : rowItem.width + 16
            height: 1
            color: root.dark ? "#3f3d3d" : "#eaeaea"
        }
    }

    InfoRow {
        y: 11
        label: qsTr("Name")
        value: root.printerName
        editable: root.canEdit
        inputObjectName: "printerInfoNameInput"
        onValueEdited: function(next) {
            if (!root.embedded)
                root.printerName = next;
            root.fieldEdited("name", next);
        }
    }

    InfoRow {
        y: 44
        label: qsTr("Location")
        value: root.printerLocation
        editable: root.canEdit
        inputObjectName: "printerInfoLocationInput"
        onValueEdited: function(next) {
            if (!root.embedded)
                root.printerLocation = next;
            root.fieldEdited("location", next);
        }
    }

    InfoRow {
        y: 77
        label: qsTr("Model")
        value: root.printerModel
        editable: false
        insetDivider: true
    }

    InfoRow {
        y: 110
        label: qsTr("Device Name")
        value: root.deviceName
        editable: false
    }

    InfoRow {
        y: 143
        label: root.fifthLabel
        value: root.driverVersion
        editable: false
        showDivider: false
    }
}
