// macOS 27.3 Golden Gate Keychain Access ▸ New Password Item sheet.
// Pixel-matched against macOS 27.3 NewKeychainItem-win-426x398 (426×398 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 426
    implicitHeight: 398
    width: implicitWidth
    height: implicitHeight

    property string itemName: ""
    property string accountName: ""
    property string password: ""
    property bool showPassword: false
    property bool canAdd: itemName.length > 0 && accountName.length > 0

    signal passwordAssistantRequested()
    signal canceled()
    signal added(string itemName, string accountName, string password)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disText: dark ? "#616060" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 21
        y: 20
        text: "Keychain Item Name:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 19
        y: 43
        width: 388
        height: 26
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.itemName
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.itemName = text
        }
    }

    Text {
        x: 20.5
        y: 76
        width: 386
        wrapMode: Text.WordWrap
        text: "Enter a name for this keychain item. If you are adding an Internet password item, enter its URL here (for example: https://www.apple.com)."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
        lineHeight: 1.12
    }

    Text {
        x: 20
        y: 118
        text: "Account Name:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 19
        y: 139
        width: 388
        height: 26
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountName
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.accountName = text
        }
    }

    Text {
        x: 20.5
        y: 172
        text: "Enter the account name associated with this keychain item."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
    }

    Text {
        x: 21
        y: 197
        text: "Password:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Tall password field (x:19 y:219 w:364 h:45)
    Rectangle {
        x: 19
        y: 219
        width: 364
        height: 45
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            anchors.fill: parent
            anchors.margins: 7
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            Accessible.passwordEdit: echoMode === TextInput.Password
            text: root.password
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.password = text
        }
    }

    Text {
        x: 20.5
        y: 271
        text: "Enter the password to be stored in the keychain."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
    }

    // Password Assistant key icon button (SFPasswordAssistantButton)
    Canvas {
        id: newPwKey
        x: 395; y: 243; width: 14; height: 18
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#c8c8c8" : "#555555"
            ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(6.8, 5.2, 3.6, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(6.8, 8.8); ctx.lineTo(6.8, 16.2)
            ctx.moveTo(6.8, 12.6); ctx.lineTo(9.4, 12.6)
            ctx.moveTo(6.8, 15.2); ctx.lineTo(9.0, 15.2)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { newPwKey.requestPaint() } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordAssistantRequested() }
    }

    // Password strength entropy bar (SFEntropyBarView, x: 21, y: 288.5, 360x15)
    Rectangle {
        x: 21; y: 288.5; width: 360; height: 15; radius: 4.5
        color: root.dark ? "#1a1919" : "#bbbbbb"
        clip: true
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: 14; radius: 4
            color: "#4b4b4b"
            clip: true
            Rectangle {
                x: 0.5; y: 0.5; width: parent.width - 1; height: 13; radius: 3.5
                color: "#666666"
                clip: true
                Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: 6; radius: 3; color: root.dark ? "#787878" : "#ffffff" }
                Rectangle { x: 0.5; y: 3.5; width: parent.width - 1; height: 3; color: root.dark ? "#787878" : "#ffffff" }
                Rectangle { x: 0.5; y: 6.5; width: parent.width - 1; height: 6; color: root.dark ? "#1e1e1e" : "#ffffff" }
            }
            Rectangle { x: 0.5; y: 13; width: parent.width - 1; height: 1; color: "#000000" }
        }
    }

    // Small checkbox "Show Password" (x:20 y:332 14×14)
    Item {
        x: 20
        y: 332
        width: 140
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.showPassword ? (root.dark ? "#434141" : "#dbdbdb") : root.chkFill
            Canvas {
                id: showChk
                anchors.fill: parent
                visible: root.showPassword
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.2, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.8, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { showChk.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            text: "Show Password"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.showPassword = !root.showPassword
        }
    }

    // Cancel (x:250 y:354 w:72 h:24)
    Rectangle {
        x: 250
        y: 354
        width: 72
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Add (x:334 y:354 w:72 h:24)
    Rectangle {
        x: 334
        y: 354
        width: 72
        height: 24
        radius: 6
        color: root.canAdd ? root.ctrlFill : root.disBtnFill
        Text {
            anchors.centerIn: parent
            text: "Add"
            color: root.canAdd ? root.ctrlInk : root.disText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canAdd
            onClicked: root.added(root.itemName, root.accountName, root.password)
        }
    }
}
