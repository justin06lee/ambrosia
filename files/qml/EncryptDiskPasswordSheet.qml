import QtQuick
import Ambrosia

// Finder Encrypt Disk Password Sheet (Finder.app/EncryptionPasswordSheet.nib, 552x304).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 552
    implicitHeight: 304
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool activeControls: true

    property string headingText: "You must create a password. Finder will use this password to encrypt “^0”."
    property string warningText: "Warning: Only data saved after encryption is protected. If you forget this password, you won’t be able to retrieve any data saved after encryption. Data saved before encryption may still be accessible with recovery tools.\n\nFor help creating a good password, click the key."
    property string passwordText: ""
    property string verifyText: ""
    property string hintText: ""
    readonly property bool canSubmit: passwordText.length > 0 && passwordText === verifyText && hintText.trim().length > 0

    signal helpClicked()
    signal passwordAssistantClicked()
    signal cancelClicked()
    signal encryptClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color placeholderInk: dk ? "#8c8c8c" : "#9c9c9c"
    readonly property color textControl: dk ? "#e5e5e5" : "#262626"
    readonly property color disFill: dk ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dk ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldRim: dk ? "#3f3e3e" : "#e0e0e0"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dk ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: canSubmit ? (activeControls ? "#007aff" : ctrlFill) : disFill
    readonly property color primaryInk: canSubmit ? (activeControls ? "#ffffff" : textControl) : disInk
    readonly property color keyInk: dk ? "#9e9e9e" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder emblem centered in 64x64 slot (30x24.5 pt at 37, 40)
    Canvas {
        x: 36
        y: 39
        width: 32
        height: 27
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var bg = ctx.createLinearGradient(0, 1, 0, 25)
            bg.addColorStop(0.0, "#66cdf8")
            bg.addColorStop(1.0, "#31a6e6")
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.moveTo(1, 3.5); ctx.quadraticCurveTo(1, 1, 3.5, 1)
            ctx.lineTo(10.5, 1); ctx.quadraticCurveTo(12.2, 1, 13.4, 2.5)
            ctx.lineTo(14.6, 3.8); ctx.lineTo(28.5, 3.8)
            ctx.quadraticCurveTo(31, 3.8, 31, 6.3); ctx.lineTo(31, 22.8)
            ctx.quadraticCurveTo(31, 25.3, 28.5, 25.3); ctx.lineTo(3.5, 25.3)
            ctx.quadraticCurveTo(1, 25.3, 1, 22.8); ctx.closePath()
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 5.5, 0, 25.3)
            fg.addColorStop(0.0, "#7bd8fc")
            fg.addColorStop(1.0, "#3eb6f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(1, 5.5, 30, 19.8, 2.8, 2.8)
            ctx.fill()
        }
    }

    Text {
        x: 103
        y: 20.5
        width: 429
        height: 32
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    Text {
        x: 103
        y: 60.5
        width: 396
        height: 76
        text: root.warningText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    // Form fields
    Text { x: 72; y: 142.5; width: 132; height: 16; text: "Encryption password:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.textPrimary; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle {
        x: 210.5; y: 137; width: 241.5; height: 26; radius: 7; color: root.fieldRim
        Rectangle {
            anchors.fill: parent; anchors.margins: 1; radius: 6; color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: root.passwordText; onTextEdited: root.passwordText = text
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter; clip: true; renderType: Text.NativeRendering
            }
        }
    }

    // Password Assistant key button (461, 140, 12x18)
    Item {
        x: 459; y: 139; width: 14; height: 20
        Canvas {
            anchors.fill: parent
            property color ink: root.keyInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Key head ring at top (cx=7, cy=5.5, r=3.4)
                ctx.beginPath()
                ctx.arc(7, 5.5, 3.4, 0, Math.PI * 2)
                ctx.stroke()
                // Inner cutout dot
                ctx.beginPath()
                ctx.arc(7, 4.6, 1.0, 0, Math.PI * 2)
                ctx.stroke()
                // Vertical shaft down to y=17.5 with two side teeth
                ctx.beginPath()
                ctx.moveTo(7, 8.9); ctx.lineTo(7, 17.5)
                ctx.moveTo(7, 13.5); ctx.lineTo(9.4, 13.5)
                ctx.moveTo(7, 16.0); ctx.lineTo(9.0, 16.0)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.passwordAssistantClicked()
        }
    }

    Text { x: 72; y: 187.5; width: 132; height: 16; text: "Verify password:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.textPrimary; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle {
        x: 210.5; y: 182; width: 268.5; height: 26; radius: 7; color: root.fieldRim
        Rectangle {
            anchors.fill: parent; anchors.margins: 1; radius: 6; color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: root.verifyText; onTextEdited: root.verifyText = text
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter; clip: true; renderType: Text.NativeRendering
            }
        }
    }

    Text { x: 72; y: 232.5; width: 132; height: 16; text: "Password hint:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.textPrimary; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle {
        x: 210.5; y: 227; width: 268.5; height: 26; radius: 7; color: root.fieldRim
        Rectangle {
            anchors.fill: parent; anchors.margins: 1; radius: 6; color: root.fieldFill
            Text {
                visible: root.hintText.length === 0
                anchors.left: parent.left; anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: "Required"
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.placeholderInk
                renderType: Text.NativeRendering
            }
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: root.hintText; onTextEdited: root.hintText = text
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter; clip: true; renderType: Text.NativeRendering
            }
        }
    }

    // Circular ? help button (20, 260, 24x24)
    Rectangle {
        x: 20
        y: 260
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 15 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Cancel (353, 260, 66x24)
    Rectangle {
        x: 353
        y: 260
        width: 66
        height: 24
        radius: 7
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Encrypt Disk (431, 260, 101x24)
    Rectangle {
        x: 431
        y: 260
        width: 101
        height: 24
        radius: 7
        color: encMa.pressed && root.canSubmit ? (root.activeControls ? "#0066d6" : root.ctrlPressed) : root.primaryFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Encrypt Disk"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.primaryInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: encMa
            anchors.fill: parent
            enabled: root.canSubmit
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.encryptClicked()
        }
    }
}
