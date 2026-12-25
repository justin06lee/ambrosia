import QtQuick
import Ambrosia 1.0

// FileVault/APFS encrypted volume unlock sheet matched to macOS 27.3
// DiskUnlock.bundle/DiskUnlock.nib (430x244).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptText: ""
    property string selectedUser: "Item 1"
    property string passwordText: ""
    property string hintText: ""
    property bool rememberInKeychain: false

    signal unlockRequested(string user, string password, bool rememberInKeychain)
    signal showHintRequested()
    signal cancelled()
    signal helpRequested()

    implicitWidth: 430
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color chkLabelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color iconTint: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color controlBg: dark ? "#353333" : "#ebebeb"
    readonly property color controlHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color controlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia Canvas exclamation padlock emblem (64x70 at 20,16.5)
    Canvas {
        x: 20
        y: 16.5
        width: 64
        height: 70
        property color tint: root.iconTint
        property color cutout: root.windowBg
        onTintChanged: requestPaint()
        onCutoutChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            // Padlock shackle
            ctx.strokeStyle = tint
            ctx.lineWidth = 4.6
            ctx.lineCap = "butt"
            ctx.beginPath()
            ctx.moveTo(19.0, 32.0)
            ctx.lineTo(19.0, 21.5)
            ctx.arc(32.0, 21.5, 13.0, Math.PI, 0, false)
            ctx.lineTo(45.0, 32.0)
            ctx.stroke()

            // Padlock body
            var bx = 11.2, by = 30.8, bw = 41.6, bh = 34.4, br = 6.2
            ctx.fillStyle = tint
            ctx.beginPath()
            ctx.moveTo(bx + br, by)
            ctx.lineTo(bx + bw - br, by)
            ctx.quadraticCurveTo(bx + bw, by, bx + bw, by + br)
            ctx.lineTo(bx + bw, by + bh - br)
            ctx.quadraticCurveTo(bx + bw, by + bh, bx + bw - br, by + bh)
            ctx.lineTo(bx + br, by + bh)
            ctx.quadraticCurveTo(bx, by + bh, bx, by + bh - br)
            ctx.lineTo(bx, by + br)
            ctx.quadraticCurveTo(bx, by, bx + br, by)
            ctx.closePath()
            ctx.fill()

            // Exclamation mark cutout
            ctx.fillStyle = cutout
            ctx.beginPath()
            ctx.moveTo(29.8, 37.8)
            ctx.lineTo(34.2, 37.8)
            ctx.lineTo(33.6, 51.0)
            ctx.lineTo(30.4, 51.0)
            ctx.closePath()
            ctx.fill()

            ctx.beginPath()
            ctx.arc(32.0, 56.2, 2.35, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        visible: !root.matchNib && root.promptText.length > 0
        x: 90
        y: 20
        width: 322
        height: 16
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // User row (macOS 27.3 Liquid Glass 28pt capsule popup)
    Text {
        x: 90
        y: 50.5
        width: 66
        height: 16
        text: "User:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 162
        y: 44
        width: 248
        height: 28
        radius: 14
        color: userMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            x: 14
            width: parent.width - 36
            height: parent.height
            text: root.selectedUser
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        Canvas {
            x: parent.width - 21
            y: 7
            width: 11
            height: 14
            property color ink: root.controlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 5.2)
                ctx.lineTo(5.5, 2.0)
                ctx.lineTo(9.0, 5.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 8.8)
                ctx.lineTo(5.5, 12.0)
                ctx.lineTo(9.0, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: userMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
        }
    }

    // Password row
    Text {
        x: 90
        y: 84.5
        width: 66
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 161
        y: 79
        width: 250
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.passwordText
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.passwordText = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Hint row
    Text {
        x: 90
        y: 134.5
        width: 66
        height: 16
        text: "Hint:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 162
        y: 134
        width: 248
        height: 16
        text: root.matchNib ? "" : root.hintText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Large 18x18 Liquid Glass checkbox
    Item {
        x: 92
        y: 158
        width: 290
        height: 18

        Rectangle {
            x: 0
            y: 0
            width: 18
            height: 18
            radius: 5
            color: root.rememberInKeychain ? root.chkOnBg : root.chkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.rememberInKeychain
                property color strokeInk: root.chkInk
                onStrokeInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = strokeInk
                    ctx.lineWidth = 2.0
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.5, 9.4)
                    ctx.lineTo(7.6, 12.6)
                    ctx.lineTo(13.5, 5.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 24
            y: 1.5
            height: 16
            text: "Remember this password in my keychain"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.letterSpacing: -0.15
            color: root.chkLabelInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.rememberInKeychain = !root.rememberInKeychain
        }
    }

    // Bottom 28pt Liquid Glass capsule buttons
    Rectangle {
        x: 20
        y: 196
        width: 28
        height: 28
        radius: 14
        color: helpMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 16
            color: root.controlInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 16 })
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }

    Rectangle {
        x: 56
        y: 196
        width: 90
        height: 28
        radius: 14
        color: hintMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            anchors.centerIn: parent
            text: "Show Hint"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: hintMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showHintRequested()
        }
    }

    Rectangle {
        x: 257
        y: 196
        width: 70.5
        height: 28
        radius: 14
        color: cancelMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 339.5
        y: 196
        width: 70.5
        height: 28
        radius: 14
        color: unlockMa.containsMouse ? root.controlHover : root.controlBg

        Text {
            anchors.centerIn: parent
            text: "Unlock"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: unlockMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unlockRequested(root.selectedUser, root.passwordText, root.rememberInKeychain)
        }
    }
}
