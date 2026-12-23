import QtQuick
import Ambrosia

// macOS 27.3 Directory Account Fields Pane — pixel-matched to CreateODAccountView.nib (630×288 pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property int selectedOption: 1
    property string accountName: ""
    property string accountPassword: ""
    property string adminUserName: "Steven Jobs"
    signal optionChanged(int option)
    signal nameReset()
    signal passwordReset()

    width: 630
    height: 288
    implicitWidth: 630
    implicitHeight: 288
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color radioInk: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderInk: dark ? "#a8a8a8" : "#8a8a8a"

    component AccountRadio: Item {
        property int optionIndex: 0
        property string label: ""
        x: 116.5
        width: 440
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.selectedOption === parent.optionIndex ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.selectedOption === parent.parent.optionIndex
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.radioDot
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.selectedOption = parent.optionIndex; root.optionChanged(parent.optionIndex) }
        }
    }

    // Radio 0: Open Directory account
    AccountRadio {
        y: 5
        optionIndex: 0
        label: "Use my Open Directory account to administer this computer\\n"
    }

    // Name row
    Text {
        x: 20.5
        y: 45
        width: 43.5
        height: 16
        text: "Name:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
    }

    Rectangle {
        x: 69
        y: 40
        width: 219
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.accountName.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "name"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderInk
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            selectByMouse: true
            clip: true
            onTextEdited: root.accountName = text
        }
    }

    // Password row
    Text {
        x: -2
        y: 77
        width: 66
        height: 16
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
    }

    Rectangle {
        x: 69
        y: 72
        width: 219
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.accountPassword.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderInk
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.accountPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            selectByMouse: true
            clip: true
            onTextEdited: root.accountPassword = text
        }
    }

    // Radio 1: Local user account (default selected)
    AccountRadio {
        y: 117
        optionIndex: 1
        label: "Create a local user account to administer this computer"
    }

    // Radio 2: Local administrator account
    AccountRadio {
        y: 175
        optionIndex: 2
        label: "Create a local adminstrator account for \u201c" + root.adminUserName + "\u201c"
    }
}
