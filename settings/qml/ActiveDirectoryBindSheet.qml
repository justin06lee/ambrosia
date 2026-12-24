import QtQuick
import Ambrosia

// Directory Utility Active Directory Bind authentication sheet (ADSPanel, 452x218).
// Pixel-matched against macOS 27.3 Directory Utility.app (Active Directory.daplug/ADSPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 452
    implicitHeight: 218
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool matchNib: false
    property string username: ""
    property string password: ""
    property string computerOU: ""
    property bool useForAuthentication: !matchNib
    property bool useForContacts: !matchNib

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: "#017aff"
    readonly property color checkTick: "#ffffff"
    readonly property color chkText: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    // Username
    Text {
        x: 36
        y: 24
        width: 71.5
        horizontalAlignment: Text.AlignRight
        text: "Username:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 114.5
        y: 19
        width: 318.5
        height: 26
        radius: 7.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.username
            onTextEdited: root.username = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    // Password
    Text {
        x: 43.5
        y: 56
        width: 66
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 114.5
        y: 51
        width: 318.5
        height: 26
        radius: 7.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    // Computer OU
    Text {
        x: 18
        y: 88
        width: 91.5
        horizontalAlignment: Text.AlignRight
        text: "Computer OU:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 114.5
        y: 83
        width: 318.5
        height: 26
        radius: 7.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.computerOU
            onTextEdited: root.computerOU = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    // Checkboxes
    Item {
        x: 115.5
        y: 116
        width: 170
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.useForAuthentication ? root.checkActiveFill : root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.useForAuthentication
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use for authentication"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useForAuthentication = !root.useForAuthentication
        }
    }

    Item {
        x: 115.5
        y: 138
        width: 150
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.useForContacts ? root.checkActiveFill : root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.useForContacts
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Use for contacts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useForContacts = !root.useForContacts
        }
    }

    // Cancel (288, 174, 66x24)
    Rectangle {
        x: 288
        y: 174
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK (366, 174, 66x24)
    Rectangle {
        x: 366
        y: 174
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
