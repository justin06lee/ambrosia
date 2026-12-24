import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 443
    implicitHeight: 216
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string userName: ""
    property string password: ""
    signal switchUserRequested()
    signal cancelRequested()
    signal confirmRequested(string userName, string password)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 96; y: 88
        text: "User Name:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 173.5; y: 83; width: 250.5; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            clip: true; renderType: Text.NativeRendering
            onTextEdited: root.userName = text
        }
    }

    Text {
        x: 105; y: 120
        text: "Password:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 173.5; y: 115; width: 250.5; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            clip: true; renderType: Text.NativeRendering
            onTextEdited: root.password = text
            onAccepted: root.confirmRequested(root.userName, root.password)
        }
    }

    // Switch User… button (20, 172, 116x24, r=6)
    Rectangle {
        x: 20; y: 172; width: 116; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Switch User\u2026"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.switchUserRequested() }
    }

    // Cancel button (275, 172, 68x24, r=6)
    Rectangle {
        x: 275; y: 172; width: 68; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    // OK button (355, 172, 68x24, r=6)
    Rectangle {
        x: 355; y: 172; width: 68; height: 24; radius: 6; color: root.btnBg
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.confirmRequested(root.userName, root.password) }
    }
}
