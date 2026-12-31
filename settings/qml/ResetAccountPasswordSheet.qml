// macOS 27.3 System Settings Users & Groups Reset Account Password sheet (SystemAdministrationInterface).
// Pixel-matched against macOS 27.3 ADMChangePasswordController-win-448x304 (448×320 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 448
    implicitHeight: 320
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool hostedInSheet: false
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: matchNib ? "Hint" : ""
    property string errorText: ""

    function focusInput() {
        newPwInput.forceActiveFocus();
    }
    function clearFields() {
        newPassword = "";
        verifyPassword = "";
        passwordHint = matchNib ? "Hint" : "";
        errorText = "";
    }
    function submit() {
        if (newPassword === "") {
            errorText = qsTr("Enter a new password.");
            return;
        }
        if (newPassword !== verifyPassword) {
            errorText = qsTr("The passwords don't match.");
            return;
        }
        errorText = "";
        changePasswordRequested(newPassword, verifyPassword, passwordHint);
    }

    signal cancelled()
    signal changePasswordRequested(string newPassword, string verifyPassword, string passwordHint)

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color firstFieldFill: dark ? "#191919" : "#ffffff"
    readonly property color firstFieldBorder: dark ? "#2e2c2c" : "#ebebeb"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 20
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: qsTr("Resetting the account password doesn’t reset the password\nfor the user’s “login” keychain.")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 61
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: qsTr("To reset the password for the “login” keychain, use Keychain Access,\nlocated in the Utilities folder.")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // New Password row
    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 118
        width: 132
        horizontalAlignment: Text.AlignRight
        text: qsTr("New Password:")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 163
        y: 112
        width: 237
        height: 26
        radius: 6
        color: root.firstFieldFill
        border.width: 1
        border.color: root.firstFieldBorder

        TextInput {
            id: newPwInput
            objectName: "resetPwNewInput"
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.newPassword
            onTextEdited: { root.newPassword = text; root.errorText = ""; }
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Verify row
    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 165
        width: 132
        horizontalAlignment: Text.AlignRight
        text: qsTr("Verify:")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 163
        y: 159
        width: 266
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: verifyPwInput
            objectName: "resetPwVerifyInput"
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextEdited: { root.verifyPassword = text; root.errorText = ""; }
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Password Hint row
    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 209
        width: 132
        horizontalAlignment: Text.AlignRight
        text: qsTr("Password Hint:")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 227
        width: 132
        horizontalAlignment: Text.AlignRight
        text: qsTr("(Recommended)")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 163
        y: 203
        width: 266
        height: 44
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.WordWrap
            text: root.passwordHint
            onTextChanged: if (root.passwordHint !== text) root.passwordHint = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    Text {
        visible: root.errorText !== ""
        anchors.left: parent.left; anchors.leftMargin: 20; y: 254; width: 408
        text: root.errorText
        color: Theme.color.palette.red
        font.family: Theme.uiFont; font.pixelSize: 11
        elide: Text.ElideRight
    }

    // Cancel button (x:217.5 y:276 w:66 h:24)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 217.5
        y: 276
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? root.btnPressed : root.btnFill

        Text { anchors.centerIn: parent; text: qsTr("Cancel"); color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelArea; objectName: "resetPwCancelBtn"; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // Change Password button (x:295.5 y:276 w:132.5 h:24)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 295.5
        y: 276
        width: 132.5
        height: 24
        radius: 6
        color: okArea.pressed ? root.btnPressed : root.btnFill

        Text { anchors.centerIn: parent; text: qsTr("Change Password"); color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: okArea; objectName: "resetPwSubmitBtn"; anchors.fill: parent; onClicked: root.submit() }
    }
}
