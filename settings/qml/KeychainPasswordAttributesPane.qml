// macOS 26 Keychain Access Password Editor Attributes tab pane (PasswordEditor-Attributes_t0i0-488x277).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 488
    implicitHeight: 277

    property bool isDark: Theme.dark
    property string itemName: ""
    property string itemKind: ""
    property string accountName: ""
    property string whereText: ""
    property string comments: ""
    property bool showPassword: false
    property string passwordText: ""
    property bool dirty: false
    signal saveChangesClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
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
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 155; y: 0; width: 317; height: 24; radius: 6
            color: root.isDark ? "#171717" : "#ffffff"
            border.width: 1
            border.color: root.isDark ? "#3a3a3a" : "#e0e0e0"

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: parent.parent.value
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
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
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 156; y: 140; width: 315; height: 57
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            wrapMode: TextEdit.Wrap
            text: root.comments
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
            onTextChanged: if (text !== root.comments) { root.comments = text; root.dirty = true }
        }
    }

    // Show password checkbox + password field
    Item {
        x: 45.5; y: 209; width: 106; height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: root.showPassword
                ? (root.isDark ? "#484848" : "#e2e2e2")
                : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: pwChk
                anchors.fill: parent
                visible: root.showPassword
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#efefef" : "#222222"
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
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showPassword = !root.showPassword
        }
    }

    Rectangle {
        x: 155; y: 204; width: 286; height: 24; radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
            onTextEdited: { root.passwordText = text; root.dirty = true }
        }
    }

    // Save Changes button (disabled when !dirty)
    Rectangle {
        x: 376.5; y: 238; width: 94.5; height: 20; radius: 5
        color: root.dirty
            ? (root.isDark ? "#363636" : "#efefef")
            : (root.isDark ? "#2b2b2b" : "#f7f7f7")

        Text {
            anchors.centerIn: parent
            text: "Save Changes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.dirty
                ? (root.isDark ? "#e3e3e3" : "#262626")
                : (root.isDark ? "#6a6a6a" : "#c3c3c3")
            renderType: Text.QtRendering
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
