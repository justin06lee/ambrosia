import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 545
    implicitHeight: 163
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark

    property string endpointUrl: ""
    property string soapAction: ""
    property string methodNamespace: ""
    property string methodNames: ""
    property string parameters: ""

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color fieldFill: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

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
            renderType: Text.QtRendering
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
                renderType: Text.QtRendering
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
        labelOffsetY: 1.0
        value: root.parameters
        onValueEdited: function(v) { root.parameters = v }
    }
}
