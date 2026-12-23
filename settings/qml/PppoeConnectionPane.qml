// PppoeConnectionPane.qml — PPPoE account and connection settings pane
// Nib: AirPortUtility.app/PPPoeViews-view-636x212 (636x212)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 212
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string accountName: ""
    property string password: ""
    property string serviceName: ""
    property int connectionIndex: 0

    readonly property var connectionModes: ["Always On", "Automatic", "Manual"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color placeholderText: dark ? "#868686" : "#808080"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 45; y: 9; width: 204; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Account Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 255; y: 6; width: 228; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountName
            onTextEdited: root.accountName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 45; y: 37; width: 204; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 255; y: 34; width: 228; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 45; y: 65; width: 204; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Service Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 255; y: 62; width: 228; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            visible: root.serviceName.length === 0
            text: "Optional"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.serviceName
            onTextEdited: root.serviceName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 45; y: 93; width: 204; height: 17
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Connection:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Item {
        x: 253; y: 91; width: 232; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.popupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.connectionModes[root.connectionIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }
        Canvas {
            id: pppChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { pppChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.connectionIndex = (root.connectionIndex + 1) % root.connectionModes.length
        }
    }
}
