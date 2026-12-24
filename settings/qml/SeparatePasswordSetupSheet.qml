import QtQuick
import Ambrosia

// macOS 27.3 Separate Password Setup Sheet — pixel-matched to Setup Assistant.app/MBConvertiCloudToStandardAuthWindow (433x332pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool showOldPassword: false
    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: ""
    property string oldPasswordError: ""
    property string matchError: ""
    signal cancelled()
    signal submitted(string password, string hint)

    width: 433
    height: showOldPassword ? 332 : 318
    implicitWidth: 433
    implicitHeight: showOldPassword ? 332 : 318
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color placeholderInk: dark ? "#adadad" : "#8a8a8a"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color errInk: "#ff2600"

    Text {
        x: 20
        y: 20
        width: 393
        text: "Create a separate password"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        visible: !root.matchNib
        x: 20
        y: 44
        width: 393
        wrapMode: Text.WordWrap
        text: "You will no longer be able to log in or unlock your screen with your iCloud password, and you will need to remember both passwords separately."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    // Old password (optional)
    Text {
        visible: root.showOldPassword
        x: 18
        y: 96
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "Old password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        visible: root.showOldPassword
        x: 119.5
        y: 91
        width: 294.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.oldPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            onTextEdited: root.oldPassword = text
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0 && !root.matchNib
                text: "old password"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.placeholderInk
                renderType: Text.NativeRendering
            }
        }
    }

    Text {
        visible: root.showOldPassword && root.oldPasswordError.length > 0
        x: 118.5
        y: 119
        width: 296.5
        horizontalAlignment: Text.AlignHCenter
        text: root.oldPasswordError
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.errInk
        renderType: Text.NativeRendering
    }

    // New password
    Text {
        x: 18
        y: root.showOldPassword ? 140 : 126
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "New password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 119.5
        y: root.showOldPassword ? 135 : 121
        width: 294.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.newPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            onTextEdited: root.newPassword = text
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0 && !root.matchNib
                text: "new password"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.placeholderInk
                renderType: Text.NativeRendering
            }
        }
    }

    Text {
        visible: root.matchError.length > 0
        x: 118.5
        y: root.showOldPassword ? 163 : 149
        width: 296.5
        horizontalAlignment: Text.AlignHCenter
        text: root.matchError
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.errInk
        renderType: Text.NativeRendering
    }

    // Verify
    Text {
        x: 18
        y: root.showOldPassword ? 184 : 170
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 119.5
        y: root.showOldPassword ? 179 : 165
        width: 294.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            onTextEdited: root.verifyPassword = text
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0 && !root.matchNib
                text: "verify"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.placeholderInk
                renderType: Text.NativeRendering
            }
        }
    }

    // Password Hint (Recommended)
    Text {
        x: 18
        y: root.showOldPassword ? 228 : 214
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "Password Hint:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 18
        y: root.showOldPassword ? 247 : 233
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "(Recommended)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 119.5
        y: root.showOldPassword ? 223 : 209
        width: 294.5
        height: 46
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            anchors.topMargin: 5
            anchors.bottomMargin: 5
            text: root.passwordHint
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            clip: true
            onTextChanged: root.passwordHint = text
            Text {
                visible: parent.text.length === 0 && !root.matchNib
                text: "optional"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.placeholderInk
                renderType: Text.NativeRendering
            }
        }
    }

    // Cancel button
    Rectangle {
        visible: !root.matchNib
        x: 162.5
        y: root.showOldPassword ? 288 : 274
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedFill : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Use Separate Password button
    Rectangle {
        x: root.matchNib ? 379 : 245.5
        y: root.showOldPassword ? 288 : 274
        width: root.matchNib ? 34 : 167.5
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressedFill : root.btnFill

        Text {
            visible: !root.matchNib
            anchors.centerIn: parent
            text: "Use Separate Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.submitted(root.newPassword, root.passwordHint)
        }
    }
}
