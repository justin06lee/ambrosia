import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 ConfigurationProfilesUI.framework CloudConfigAuth.nib (441x154).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptText: "<Do_Not_Localize (Prompt)>"
    property string username: ""
    property string password: ""

    signal cancelClicked()
    signal connectClicked(string username, string password)

    implicitWidth: 441
    implicitHeight: 154

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color fieldInk: dark ? "#e1e1e1" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 20; y: 20; width: 401; height: 16
        text: root.promptText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 33; y: 48; width: 83; height: 16
        text: "Username:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 123; y: 43; width: 299; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 16
            text: root.username
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: root.username = text
        }
    }

    Text {
        x: 33; y: 82; width: 83; height: 16
        text: "Password:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 123; y: 77; width: 299; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 16
            text: root.password
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: root.password = text
        }
    }

    Rectangle {
        x: 258; y: 110; width: 75.5; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 345.5; y: 110; width: 75.5; height: 24; radius: 6
        color: conMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Connect"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: conMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectClicked(root.username, root.password) }
    }
}
