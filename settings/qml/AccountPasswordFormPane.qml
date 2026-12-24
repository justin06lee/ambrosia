import QtQuick
import Ambrosia

// Admin Account Password / Verify / Password Hint form (ADMAddRecordController-view-453x155, 453x155pt).
// Measured against macOS 27.3 SystemAdministrationInterface ADMAddRecordController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 453
    implicitHeight: 155
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string passwordText: ""
    property string verifyText: ""
    property string hintText: ""
    property string errorMessage: "The password is incorrect."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color errorColor: "#ff2600"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#434242" : "#d0d0d0"
    readonly property color secureFill: dark ? "#171717" : "#ffffff"
    readonly property color secureBorder: dark ? "#3f3e3e" : "#e5e5e5"
    readonly property color placeholderColor: dark ? "#aeaeae" : "#9c9c9c"
    readonly property color hintPlaceholderColor: dark ? "#b8b8b8" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 60
        y: 5
        width: 66
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.primaryText
    }

    Rectangle {
        x: 133
        y: 0
        width: 272
        height: 26
        radius: 7.5
        color: root.secureFill
        border.width: 1
        border.color: root.secureBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Required"
            visible: pwInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.placeholderColor
        }

        TextInput {
            id: pwInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            onTextChanged: root.passwordText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.primaryText
            clip: true
        }
    }

    Text {
        x: 132
        y: 28
        width: 274
        height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.errorMessage
        visible: root.errorMessage.length > 0
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        color: root.errorColor
    }

    Text {
        x: 83
        y: 49
        width: 43
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.primaryText
    }

    Rectangle {
        x: 133
        y: 44
        width: 301
        height: 26
        radius: 7.5
        color: root.secureFill
        border.width: 1
        border.color: root.secureBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Verify"
            visible: verInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.placeholderColor
        }

        TextInput {
            id: verInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyText
            onTextChanged: root.verifyText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.primaryText
            clip: true
        }
    }

    Text {
        x: 31.5
        y: 89
        width: 94.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password Hint:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.primaryText
    }

    Text {
        x: 30.5
        y: 107
        width: 94.5
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "(Recommended)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        color: root.primaryText
    }

    Rectangle {
        x: 133
        y: 88
        width: 301
        height: 48
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Hint (Recommended)"
            visible: hintInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.hintPlaceholderColor
        }

        TextEdit {
            id: hintInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            anchors.topMargin: 5
            anchors.bottomMargin: 5
            text: root.hintText
            onTextChanged: root.hintText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.primaryText
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }
}
