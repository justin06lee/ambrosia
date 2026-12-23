// KeychainConfirmAccessSheet.qml — macOS 27.3 Golden Gate SecurityAgent Keychain Confirm Access dialog
// Nib: SecurityAgent.bundle/ConfirmAccess-win-434x182 (434x182)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 434
    implicitHeight: 182
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string heading: ""
    property string detail: ""
    property string userName: ""
    property string password: ""
    signal helpClicked()
    signal alwaysAllowClicked()
    signal denyClicked()
    signal allowClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        visible: root.heading.length > 0
        x: 94; y: 20; width: 322; height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
    }

    Text {
        visible: root.detail.length > 0
        x: 94; y: 44; width: 322; height: 14
        text: root.detail
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
    }

    Text {
        x: 94; y: 70; width: 73.5; height: 16
        text: "User Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 174.5; y: 65; width: 240.5; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.userName
            onTextChanged: root.userName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Text {
        x: 94; y: 98; width: 73.5; height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 174.5; y: 93; width: 240.5; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.password
            onTextChanged: root.password = text
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Circular help button (?)
    Rectangle {
        x: 20; y: 138; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 138; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    ActionBtn { x: 96; width: 102.5; label: "Always Allow"; onClicked: root.alwaysAllowClicked() }
    ActionBtn { x: 244; width: 79; label: "Deny"; onClicked: root.denyClicked() }
    ActionBtn { x: 335; width: 79; label: "Allow"; onClicked: root.allowClicked() }
}
