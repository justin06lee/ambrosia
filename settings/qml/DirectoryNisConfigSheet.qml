import QtQuick
import Ambrosia

// Directory Utility NIS Server Configuration sheet (NISPanel, 451x326).
// Pixel-matched against macOS 27.3 Directory Utility.app (NIS.daplug/NISPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 451
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string domainName: ""
    property string serversText: ""
    property bool useForAuthentication: false

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelText: dark ? "#e3e3e3" : "#343434"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color scrollBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color scrollBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 20
        y: 14
        text: "NIS Server Configuration"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        renderType: Text.QtRendering
    }

    Text {
        x: 38
        y: 46
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Domain name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 134
        y: 41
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
        y: 74
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Servers:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 135
        y: 74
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
        y: 152
        width: 312
        text: "Add NIS server name(s) or IP address(es) for better\nsecurity. You must use IP address(es) if DNS is not\navailable on your network."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.labelText
        renderType: Text.QtRendering
    }

    // Checkbox: Use NIS domain for authentication (20, 210, 16x16)
    Item {
        x: 20
        y: 210
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.useForAuthentication ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.useForAuthentication
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e7e7e7" : "#2c2c2c"
            }
        }

        Text {
            x: 22
            y: 0
            text: "Use NIS domain for authentication"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkLabelText
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.useForAuthentication = !root.useForAuthentication
        }
    }

    Text {
        x: 40
        y: 234
        width: 400
        text: "Enabling use for authentication will add the directory domain\n\"/NIS/<domain name>\" to the authentication search policy."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.labelText
        renderType: Text.QtRendering
    }

    // Cancel button (287, 282, 66x24)
    Rectangle {
        x: 287
        y: 282
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (365, 282, 66x24)
    Rectangle {
        x: 365
        y: 282
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
