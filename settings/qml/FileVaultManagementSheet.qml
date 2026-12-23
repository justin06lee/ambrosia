import QtQuick
import Ambrosia

// FileVault Disk Encryption Management sheet (Setup Assistant FDEManagement, 561x422).
// Pixel-matched against macOS 27.3 Setup Assistant.app (FDEManagement.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 561
    implicitHeight: 422
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: ""
    property var users: []
    property int selectedIndex: -1
    property bool canContinue: true
    property bool volumePasswordMode: false
    property alias volumePassword: volPwdInput.text

    signal cancelled()
    signal continueClicked(int selectedIndex)
    signal authorizeClicked(string password)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnText: dark ? "#616060" : "#b6b6b6"

    Text {
        x: 18
        y: 20
        width: 525
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Rectangle {
        visible: !root.volumePasswordMode
        x: 20
        y: 44
        width: 521
        height: 314
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.users
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 24
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.selectedIndex === index ? "#ffffff" : root.labelText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Item {
        visible: root.volumePasswordMode
        anchors.fill: parent

        Text {
            x: 18; y: 44; width: 111; height: 16
            text: "Volume Password"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 135; y: 40; width: 305.5; height: 24; radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                id: volPwdInput
                anchors.fill: parent
                anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText
                clip: true
                onAccepted: root.authorizeClicked(text)
            }
        }

        Rectangle {
            x: 448.5; y: 40; width: 92.5; height: 24; radius: 6
            color: root.btnFill
            Text {
                anchors.centerIn: parent
                text: "Authorize…"
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.btnText
            }
            MouseArea { anchors.fill: parent; onClicked: root.authorizeClicked(root.volumePassword) }
        }
    }

    Rectangle {
        x: 384.5
        y: 378
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 462.5
        y: 378
        width: 78.5
        height: 24
        radius: 6
        color: root.canContinue ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canContinue ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canContinue
            onClicked: root.continueClicked(root.selectedIndex)
        }
    }
}
