import QtQuick
import QtQuick.Effects
import Ambrosia

// Encrypt Disk password sheet, pixel-matched to macOS 26 Finder's
// EncryptionPasswordSheet.nib (552×304 pt).
Item {
    id: sheet

    property var finder: null
    property bool activeControls: true
    property url iconSource: "qrc:/qt/qml/Files/art/folder.svg"
    property alias cardItem: card

    property string diskName: "^0"
    property string password: ""
    property string verifyPassword: ""
    property string passwordHint: ""
    property string errorText: ""
    property var onEncrypt: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#d9d9d9"
    readonly property color placeholderInk: Theme.dark ? "#6d6d6d" : "#9c9c9c"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"
    readonly property color errorInk: Theme.dark ? "#ff6961" : "#d70015"

    function open(name, cb) {
        diskName = name || "Volume";
        password = "";
        verifyPassword = "";
        passwordHint = "";
        errorText = "";
        onEncrypt = cb || null;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        onEncrypt = null;
    }

    function submit() {
        if (password === "" || password !== verifyPassword) {
            errorText = "The passwords do not match.";
            return;
        }
        if (passwordHint.trim() === "" || passwordHint === password) {
            errorText = "The hint and password cannot match.";
            return;
        }
        const cb = onEncrypt;
        const pw = password;
        const hint = passwordHint.trim();
        visible = false;
        onEncrypt = null;
        if (cb) cb(pw, hint);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 552
        height: 304
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Volume / folder icon (20, 20, 64×64 pt).
        Image {
            x: 20
            y: 20
            width: 64
            height: 64
            source: sheet.iconSource
            sourceSize: Qt.size(128, 128)
            smooth: true
        }

        // Heading (103, 20, 429×32 pt, 13pt Bold).
        Text {
            x: 103
            y: 20
            width: 429
            text: "You must create a password. Finder will use this password to encrypt “" + sheet.diskName + "”."
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            color: sheet.headingInk
        }

        // Warning paragraph (103, 60, 390×70 pt, 11pt Regular).
        Text {
            x: 103
            y: 60
            width: 390
            text: "Warning: Only data saved after encryption is protected. If you forget this password, you won’t be able to retrieve any data saved after encryption. Data saved before encryption may still be accessible with recovery tools.\n\nFor help creating a good password, click the key."
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.letterSpacing: -0.15
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Encryption password: row (y = 138).
        Text {
            x: 70
            y: 142
            width: 134.5
            height: 16
            text: "Encryption password:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            x: 210.5
            y: 137
            width: 241.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: pwInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                text: sheet.password
                onTextEdited: { sheet.password = text; sheet.errorText = ""; }
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.labelInk
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: verifyInput.forceActiveFocus()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Inline error message (211.5, 165, 11pt).
        Text {
            visible: sheet.errorText !== ""
            x: 211.5
            y: 165
            width: 266.5
            height: 14
            text: sheet.errorText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: sheet.errorInk
            verticalAlignment: Text.AlignVCenter
        }

        // Verify password: row (y = 183).
        Text {
            x: 70
            y: 187
            width: 134.5
            height: 16
            text: "Verify password:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            x: 210.5
            y: 182
            width: 268.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: verifyInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: verifyInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                text: sheet.verifyPassword
                onTextEdited: { sheet.verifyPassword = text; sheet.errorText = ""; }
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.labelInk
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: hintInput.forceActiveFocus()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Password hint: row (y = 228).
        Text {
            x: 70
            y: 232
            width: 134.5
            height: 16
            text: "Password hint:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        Rectangle {
            x: 210.5
            y: 227
            width: 268.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: hintInput.activeFocus ? "#017aff" : sheet.fieldRim

            Text {
                x: 7
                y: 0
                width: parent.width - 14
                height: parent.height
                visible: hintInput.text === ""
                text: "Required"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.placeholderInk
                verticalAlignment: Text.AlignVCenter
            }

            TextInput {
                id: hintInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.passwordHint
                onTextEdited: { sheet.passwordHint = text; sheet.errorText = ""; }
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.labelInk
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Circular Help button (?, 20, 260, 24×24 pt).
        Rectangle {
            x: 20
            y: 260
            width: 24
            height: 24
            radius: 12
            color: helpArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "?"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 14
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: helpArea
                anchors.fill: parent
                onClicked: sheet.errorText = "Use a strong passphrase you can remember."
            }
        }

        // Cancel button (353, 260, 66×24 pt, radius 6).
        Rectangle {
            x: 353
            y: 260
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Encrypt Disk primary button (431, 260, 101×24 pt, radius 6).
        Rectangle {
            x: 431
            y: 260
            width: 101
            height: 24
            radius: 6
            color: encArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "Encrypt Disk"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
            }

            MouseArea {
                id: encArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
}
