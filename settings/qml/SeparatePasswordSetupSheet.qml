import QtQuick
import Ambrosia

// macOS 27.3 Separate Password Setup Sheet — pixel-matched to Setup Assistant.app/MBConvertiCloudToStandardAuthWindow (433x332pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: ""
    property string oldPasswordError: "Incorrect password"
    property string matchError: "Passwords do not match"
    signal cancelled()
    signal submitted(string password, string hint)

    width: 433
    height: 332
    implicitWidth: 433
    implicitHeight: 332
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color placeholderInk: dark ? "#adadad" : "#8a8a8a"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedFill: dark ? "#4c4b4b" : "#dedede"
    readonly property color errInk: "#ff2600"

    Text {
        x: 20
        y: 20
        width: 393
        text: "Create a separate password"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 44
        width: 393
        wrapMode: Text.WordWrap
        text: "You will no longer be able to log in or unlock your screen with your iCloud password, and you will need to remember both passwords separately."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    // Old password
    Text {
        x: 18
        y: 96
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "Old password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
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
            color: root.labelInk
            renderType: Text.QtRendering
            selectByMouse: true
            clip: true
            onTextEdited: root.oldPassword = text
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "old password"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.placeholderInk
                renderType: Text.QtRendering
            }
        }
    }

    Text {
        visible: root.oldPasswordError.length > 0
        x: 118.5
        y: 119
        width: 296.5
        horizontalAlignment: Text.AlignHCenter
        text: root.oldPasswordError
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.errInk
        renderType: Text.QtRendering
    }

    // New password
    Text {
        x: 18
        y: 140
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "New password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 119.5
        y: 135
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
            color: root.labelInk
            renderType: Text.QtRendering
            selectByMouse: true
            clip: true
            onTextEdited: root.newPassword = text
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "new password"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.placeholderInk
                renderType: Text.QtRendering
            }
        }
    }

    Text {
        visible: root.matchError.length > 0
        x: 118.5
        y: 163
        width: 296.5
        horizontalAlignment: Text.AlignHCenter
        text: root.matchError
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.errInk
        renderType: Text.QtRendering
    }

    // Verify
    Text {
        x: 18
        y: 184
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 119.5
        y: 179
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
            color: root.labelInk
            renderType: Text.QtRendering
            selectByMouse: true
            clip: true
            onTextEdited: root.verifyPassword = text
            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: parent.text.length === 0
                text: "verify"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.placeholderInk
                renderType: Text.QtRendering
            }
        }
    }

    // Password Hint (Recommended)
    Text {
        x: 18
        y: 228
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "Password Hint:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Text {
        x: 18
        y: 247
        width: 94.5
        horizontalAlignment: Text.AlignRight
        text: "(Recommended)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 119.5
        y: 223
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
            color: root.labelInk
            renderType: Text.QtRendering
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            clip: true
            onTextChanged: root.passwordHint = text
            Text {
                visible: parent.text.length === 0
                text: "optional"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.placeholderInk
                renderType: Text.QtRendering
            }
        }
    }

    // Cancel button
    Rectangle {
        x: 162.5
        y: 288
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedFill : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            renderType: Text.QtRendering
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
        x: 245.5
        y: 288
        width: 167.5
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressedFill : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Use Separate Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.submitted(root.newPassword, root.passwordHint)
        }
    }
}
