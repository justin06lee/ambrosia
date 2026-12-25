// macOS 27.3 Golden Gate Apple Watch Unlock authentication setup sheet (CSKAuthenticationController, 497x195).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 497
    implicitHeight: 195

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property string userName: ""
    property string password: ""
    signal cancelClicked()
    signal continueClicked(string userName, string password)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 84
        y: 20
        width: 393
        text: "Enter password to continue setup."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 84
        y: 44
        width: 393
        text: "To setup your Apple Watch to unlock your Mac, enter the password for\nuser account."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 84.5
        width: 155
        text: "User Name:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 162.5
        y: 79
        width: 230
        height: 26
        radius: 6.5
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Text {
            visible: userInput.text.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Admin User Name"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#9e9e9e" : "#767676"
            renderType: Text.NativeRendering
        }

        TextInput {
            id: userInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
            onTextEdited: root.userName = text
        }
    }

    Text {
        x: 0
        y: 116.5
        width: 155
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 162.5
        y: 111
        width: 230
        height: 26
        radius: 6.5
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Text {
            visible: passInput.text.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Enter Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#9e9e9e" : "#767676"
            renderType: Text.NativeRendering
        }

        TextInput {
            id: passInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
            onTextEdited: root.password = text
        }
    }

    Rectangle {
        x: 320.5
        y: 151
        width: 66
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 398.5
        y: 151
        width: 78.5
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continueClicked(root.userName, root.password)
        }
    }
}
