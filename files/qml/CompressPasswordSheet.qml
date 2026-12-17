import QtQuick
import QtQuick.Effects
import Ambrosia

// Compress with Password modal sheet, pixel-matched to macOS 26 Finder's
// CompressionPasswordSheet.nib (397×178 pt).
Item {
    id: sheet

    property bool activeControls: true
    property alias cardItem: card

    property string password: ""
    property string verifyPassword: ""
    property var onConfirm: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#d9d9d9"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function open(cb) {
        password = "";
        verifyPassword = "";
        onConfirm = cb || null;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        onConfirm = null;
    }

    function submit() {
        if (password === "" || password !== verifyPassword)
            return;
        const cb = onConfirm;
        const pw = password;
        visible = false;
        onConfirm = null;
        if (cb) cb(pw);
    }

    anchors.fill: parent
    visible: false
    z: 50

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
        width: 397
        height: 178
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

        // Heading ("Choose a password for the archive.", 20, 20, 357×16 pt, 13pt Regular).
        Text {
            x: 20
            y: 20
            width: 357
            height: 16
            text: "Choose a password for the archive."
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Password: label (78.5, 60, right edge 140.5).
        Text {
            x: 20
            y: 60
            width: 120.5
            height: 16
            text: "Password:"
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
        }

        // Password field (frame 148.5, 56, 228.5×24 -> outer rim 147.5, 55, 230.5×26, r=7).
        Rectangle {
            x: 147.5
            y: 55
            width: 230.5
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
                onTextEdited: sheet.password = text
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

        // Verify password: label (40, 94, right edge 140.5).
        Text {
            x: 20
            y: 94
            width: 120.5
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

        // Verify password field (frame 148.5, 90, 228.5×24 -> outer rim 147.5, 89, 230.5×26, r=7).
        Rectangle {
            x: 147.5
            y: 89
            width: 230.5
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
                onTextEdited: sheet.verifyPassword = text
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

        // Cancel button (213.5, 134, 66×24 pt, radius 6).
        Rectangle {
            x: 213.5
            y: 134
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

        // Compress primary button (291.5, 134, 85.5×24 pt, radius 6).
        Rectangle {
            x: 291.5
            y: 134
            width: 85.5
            height: 24
            radius: 6
            color: compArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "Compress"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
            }

            MouseArea {
                id: compArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
}
