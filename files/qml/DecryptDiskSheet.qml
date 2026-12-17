import QtQuick
import QtQuick.Effects
import Ambrosia

// Turn Off Encryption / Unlock Disk password sheet, pixel-matched to macOS 26
// Finder's DecryptionPasswordSheet.nib (430×157 pt).
Item {
    id: sheet

    property var finder: null
    property bool activeControls: true
    property url iconSource: "qrc:/qt/qml/Files/art/folder.svg"
    property alias cardItem: card

    property string diskName: "^0"
    property string password: ""
    property var onDecrypt: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#d9d9d9"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function open(name, cb) {
        diskName = name || "Volume";
        password = "";
        onDecrypt = cb || null;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        onDecrypt = null;
    }

    function submit() {
        if (password === "")
            return;
        const cb = onDecrypt;
        const pw = password;
        visible = false;
        onDecrypt = null;
        if (cb) cb(pw);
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
        width: 430
        height: 157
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

        // Volume / folder icon (36, 36, 32×32 pt inside 20,20,64×64 slot).
        Image {
            x: 36
            y: 36
            width: 32
            height: 32
            source: sheet.iconSource
            sourceSize: Qt.size(64, 64)
            smooth: true
        }

        // Heading (103, 20, 309×16 pt, 13pt Bold).
        Text {
            x: 103
            y: 20
            width: 309
            height: 16
            text: "A password is required to turn off encryption."
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Subtitle (103, 44, 309×14 pt, 11pt Regular).
        Text {
            x: 103
            y: 44
            width: 309
            height: 14
            text: "Please enter the password for “" + sheet.diskName + "”."
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Password: label (103, 77, 64×16 pt).
        Text {
            x: 103
            y: 77
            width: 64
            height: 16
            text: "Password:"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Password field (frame 172, 73, 238×24 -> outer rim 171, 72, 240×26, r=7).
        Rectangle {
            x: 171
            y: 72
            width: 240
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
                Keys.onReturnPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Circular Help button (?, 20, 113, 24×24 pt).
        Rectangle {
            x: 20
            y: 113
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
            }
        }

        // Cancel button (189, 113, 66×24 pt, radius 6).
        Rectangle {
            x: 189
            y: 113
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

        // Turn Off Encryption primary button (267, 113, 143×24 pt, radius 6).
        Rectangle {
            x: 267
            y: 113
            width: 143
            height: 24
            radius: 6
            color: decArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: "Turn Off Encryption"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
            }

            MouseArea {
                id: decArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: sheet.dismiss()
}
