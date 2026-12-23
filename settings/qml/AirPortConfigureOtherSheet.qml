import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string addressText: ""
    property string passwordText: ""

    signal cancelled()
    signal confirmed()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 520
    implicitHeight: 191

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 102; y: 20; width: 400; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Enter the address and password:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.primaryInk
    }

    Text {
        x: 102; y: 73; width: 66; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Address:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }
    Rectangle {
        x: 173; y: 68; width: 328; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.addressText; onTextEdited: root.addressText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
    }

    Text {
        x: 102; y: 107; width: 66; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }
    Rectangle {
        x: 173; y: 102; width: 328; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
            text: root.passwordText; onTextEdited: root.passwordText = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk; clip: true
        }
    }

    // Cancel (356, 147, 66x24) & OK (434, 147, 66x24)
    Rectangle {
        x: 356; y: 147; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 434; y: 147; width: 66; height: 24; radius: 6
        color: okMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.confirmed() }
    }
}
