import QtQuick
import Ambrosia

// Directory Utility NIS Server Configuration sheet (NISPanel, 451x332).
// Pixel-matched against macOS 26 Directory Utility.app (NIS.daplug/NISPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 451
    implicitHeight: 332
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string domainName: ""
    property string serversText: ""
    property bool useForAuthentication: false

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color scrollBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color scrollBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 20
        y: 20
        text: "NIS Server Configuration"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Text {
        x: 38
        y: 52
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Domain name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 134
        y: 47
        width: 298
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.domainName
            onTextEdited: root.domainName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 38
        y: 80
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Servers:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 135
        y: 80
        width: 296
        height: 70
        color: root.scrollBg
        border.width: 1
        border.color: root.scrollBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            text: root.serversText
            onTextChanged: root.serversText = text
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.labelText
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    Text {
        x: 135
        y: 158
        width: 296
        text: "Add NIS server name(s) or IP address(es) for better security. You must use IP address(es) if DNS is not available on your network."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    // Checkbox: Use NIS domain for authentication (20, 216, 16x16)
    Item {
        x: 20
        y: 216
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useForAuthentication ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.useForAuthentication
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }

        Text {
            x: 22
            y: 0
            text: "Use NIS domain for authentication"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.useForAuthentication = !root.useForAuthentication
        }
    }

    Text {
        x: 40
        y: 240
        width: 392
        text: "Enabling use for authentication will add the directory domain \n\"/NIS/<domain name>\" to the\u00a0authentication search policy."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    // Cancel button (287, 288, 66x24)
    Rectangle {
        x: 287
        y: 288
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (365, 288, 66x24)
    Rectangle {
        x: 365
        y: 288
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
