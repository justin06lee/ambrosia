import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 545
    implicitHeight: 163
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark

    property string endpointUrl: ""
    property string soapAction: ""
    property string methodNamespace: ""
    property string methodNames: ""
    property string parameters: ""

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    component SoapFieldRow: Item {
        id: rowItem
        property string labelText: ""
        property string value: ""
        property real labelOffsetY: 0
        signal valueEdited(string nextValue)
        x: 0
        width: root.width
        height: 24

        Text {
            x: 117 - implicitWidth
            y: 4.5 + rowItem.labelOffsetY
            text: rowItem.labelText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 129.5
            y: 0
            width: 406
            height: 24
            radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: rowItem.value
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelInk
                clip: true
                selectByMouse: true
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                onTextEdited: rowItem.valueEdited(text)
            }
        }
    }

    SoapFieldRow {
        y: 9
        labelText: "SOAP Endpoint URL:"
        value: root.endpointUrl
        onValueEdited: function(v) { root.endpointUrl = v }
    }

    SoapFieldRow {
        y: 39
        labelText: "SOAP Action:"
        value: root.soapAction
        onValueEdited: function(v) { root.soapAction = v }
    }

    SoapFieldRow {
        y: 69
        labelText: "Method Namespace:"
        value: root.methodNamespace
        onValueEdited: function(v) { root.methodNamespace = v }
    }

    SoapFieldRow {
        y: 100
        labelText: "Method Names:"
        labelOffsetY: -2.0
        value: root.methodNames
        onValueEdited: function(v) { root.methodNames = v }
    }

    SoapFieldRow {
        y: 130
        labelText: "Parameters:"
        labelOffsetY: -1.0
        value: root.parameters
        onValueEdited: function(v) { root.parameters = v }
    }
}
