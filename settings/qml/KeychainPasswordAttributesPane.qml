// macOS 27.3 Golden Gate Keychain Access Password Editor Attributes tab pane (PasswordEditor-Attributes_t0i0-488x277).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 488
    implicitHeight: 277

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false
    property string itemName: ""
    property string itemKind: ""
    property string accountName: ""
    property string whereText: ""
    property string comments: ""
    property bool showPassword: false
    property string passwordText: ""
    property bool dirty: false
    signal passwordAssistantClicked()
    signal saveChangesClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component FieldRow: Item {
        property string label: ""
        property string value: ""
        signal edited(string text)
        width: 488; height: 24

        Text {
            x: 20; width: 128.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 155; y: 0; width: 317; height: 24; radius: 6
            color: root.dark ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: parent.parent.value
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
                onTextEdited: parent.parent.edited(text)
            }
        }
    }

    FieldRow { y: 19; label: "Name:"; value: root.itemName; onEdited: function(t) { root.itemName = t; root.dirty = true } }
    FieldRow { y: 49; label: "Kind:"; value: root.itemKind; onEdited: function(t) { root.itemKind = t; root.dirty = true } }
    FieldRow { y: 79; label: "Account:"; value: root.accountName; onEdited: function(t) { root.accountName = t; root.dirty = true } }
    FieldRow { y: 109; label: "Where:"; value: root.whereText; onEdited: function(t) { root.whereText = t; root.dirty = true } }

    // Comments multiline box
    Text {
        x: 20; y: 141.5; width: 128.5
        horizontalAlignment: Text.AlignRight
        text: "Comments:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 156; y: 140; width: 315; height: 57
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e5e5e5"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            wrapMode: TextEdit.Wrap
            text: root.comments
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            onTextChanged: if (text !== root.comments) { root.comments = text; root.dirty = true }
        }
    }

    // Show password checkbox + password field
    Item {
        x: 45.5; y: 209; width: 106; height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: root.showPassword
                ? "#017aff"
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: pwChk
                anchors.fill: parent
                visible: root.showPassword
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.3, 7.2); ctx.lineTo(5.9, 10.0); ctx.lineTo(10.7, 4.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Show password:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showPassword = !root.showPassword
        }
    }

    Rectangle {
        x: 155; y: 204; width: 286; height: 24; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            Accessible.passwordEdit: echoMode === TextInput.Password
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            onTextEdited: { root.passwordText = text; root.dirty = true }
        }
    }

    // Password Assistant key icon button (SFPasswordAssistantButton, x: 454, y: 207)
    Canvas {
        id: pwAttrKey
        visible: !root.matchNib
        x: 453; y: 207; width: 14; height: 18
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#c8c8c8" : "#555555"
            ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(6.8, 5.2, 3.6, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(6.8, 8.8); ctx.lineTo(6.8, 16.2)
            ctx.moveTo(6.8, 12.6); ctx.lineTo(9.4, 12.6)
            ctx.moveTo(6.8, 15.2); ctx.lineTo(9.0, 15.2)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { pwAttrKey.requestPaint() } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordAssistantClicked() }
    }

    // Save Changes button (disabled when !dirty)
    Rectangle {
        x: 376.5; y: 238; width: 94.5; height: 20; radius: 5
        color: root.dirty
            ? (root.dark ? "#363636" : "#efefef")
            : (root.dark ? "#2a2a2a" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: "Save Changes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dirty
                ? (root.dark ? "#e0e0e0" : "#242424")
                : (root.dark ? "#616060" : "#b8b8b8")
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.dirty
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.dirty = false
                root.saveChangesClicked()
            }
        }
    }
}
