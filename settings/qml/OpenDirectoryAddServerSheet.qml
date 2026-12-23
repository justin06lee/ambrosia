// OpenDirectoryAddServerSheet.qml — macOS 27.3 OpenDirectory / Active Directory Add Server sheet
// Nib: OpenDirectoryConfigUI.framework/ODCAddServerSheet-win-438x474 (438x474)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 438
    implicitHeight: 474
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string serverName: ""
    property string clientComputerId: ""
    property string userName: ""
    property string password: ""
    property string adClientComputerId: ""
    property string adAdminUser: ""
    property string adAdminPassword: ""
    signal serverDropdownClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnFill: dark ? "#2c2c2c" : "#e9e9e9"

    onDarkChanged: odComboChev.requestPaint()

    // Server combo box row
    Text {
        x: 16; y: 24; width: 46; height: 16
        text: "Server:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 70.5; y: 19; width: 348.5; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6; y: 0; width: parent.width - 36; height: parent.height
            text: root.serverName
            onTextChanged: root.serverName = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }

        Rectangle {
            x: 320; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: root.comboBtnFill

            Canvas {
                id: odComboChev
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlInk
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.3, 7.2); ctx.lineTo(11.75, 10.6); ctx.lineTo(15.2, 7.2)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { odComboChev.requestPaint() } }
            }
            MouseArea { anchors.fill: parent; onClicked: root.serverDropdownClicked() }
        }
    }

    // Helper description under Server combo
    Text {
        x: 20; y: 54; width: 398
        text: "You can enter the address of an Open Directory Server or Active Directory Domain."
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk
        wrapMode: Text.WordWrap
    }

    // Section 1: Client Computer ID / User Name / Password
    Text {
        x: 16; y: 96; width: 122; height: 16
        text: "Client Computer ID:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 146.5; y: 91; width: 272.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.clientComputerId; onTextChanged: root.clientComputerId = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    Text {
        x: 16; y: 130; width: 122; height: 16
        text: "User Name:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 146.5; y: 125; width: 272.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.userName; onTextChanged: root.userName = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    Text {
        x: 16; y: 164; width: 122; height: 16
        text: "Password:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 146.5; y: 159; width: 272.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password; onTextChanged: root.password = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    // Section 2: Active Directory Settings
    Text {
        x: 19.5; y: 259; width: 154; height: 16
        text: "Active Directory Settings:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 183; y: 259; width: 70; height: 16
        text: "(required)"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 16; y: 286; width: 157; height: 16
        text: "Client Computer ID:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 181.5; y: 281; width: 237.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.adClientComputerId; onTextChanged: root.adClientComputerId = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    Text {
        x: 16; y: 320; width: 157; height: 16
        text: "AD Admin User:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 181.5; y: 315; width: 237.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.adAdminUser; onTextChanged: root.adAdminUser = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    Text {
        x: 16; y: 354; width: 157; height: 16
        text: "AD Admin Password:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 181.5; y: 349; width: 237.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.adAdminPassword; onTextChanged: root.adAdminPassword = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    // Bottom Cancel & OK buttons
    Rectangle {
        x: 238; y: 430; width: 84; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 334; y: 430; width: 84; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
