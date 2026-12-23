// SafariImportPasswordSheet.qml — macOS 27.3 Safari Browser Data Import Master Password prompt
// Nib: Safari.framework/BrowserDataImportPasswordRequestPanel.nib (444x178)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 444
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string browserName: "Other Browser"
    property string password: ""
    property bool showError: true

    signal cancelClicked()
    signal importPasswordsClicked()

    readonly property bool canImport: !root.matchNib && root.password.length > 0
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color errorColor: "#ff2600"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color disabledTextColor: dark ? "#616161" : "#b6b6b6"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color btnDisabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    color: bgColor

    // Original Ambrosia 64x64 blue folder + shortcut emblem
    Canvas {
        id: folderIcon
        x: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            ctx.fillStyle = "#48b6f2"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 4, 4)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 6, 6)
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd0ff")
            fg.addColorStop(1.0, "#43b4f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 39, 6, 6)
            ctx.fill()

            ctx.fillStyle = "#ececec"
            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.stroke()

            ctx.fillStyle = "#1c1c1c"
            ctx.beginPath()
            ctx.moveTo(7.8, 57.5)
            ctx.quadraticCurveTo(7.4, 52.0, 11.4, 51.6)
            ctx.lineTo(11.4, 49.4)
            ctx.lineTo(15.2, 52.4)
            ctx.lineTo(11.4, 55.4)
            ctx.lineTo(11.4, 53.4)
            ctx.quadraticCurveTo(9.4, 53.7, 9.2, 57.5)
            ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { folderIcon.requestPaint() }
        }
    }

    Text {
        x: 103; y: 20; width: 321
        text: "Enter your " + root.browserName + " master password."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 103; y: 44; width: 321
        wrapMode: Text.WordWrap
        text: "Safari needs your " + root.browserName + " master password to import passwords."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Text {
        x: 103; y: 80; width: 321
        visible: root.showError
        text: "Your master password was entered incorrectly."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.errorColor
    }

    Text {
        x: 103; y: 106; width: 110
        text: "Master password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 217.5; y: 101; width: 207.5; height: 26; radius: 7
        color: root.fieldBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 6
            color: root.fieldFill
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
                color: root.labelColor
                clip: true
            }
        }
    }

    Rectangle {
        x: 213.5; y: 134; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 291.5; y: 134; width: 132.5; height: 24; radius: 6
        color: root.canImport ? (impMa.pressed ? root.btnPressed : root.btnFill) : root.btnDisabledFill
        Text {
            anchors.centerIn: parent
            text: "Import Passwords"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canImport ? root.controlTextColor : root.disabledTextColor
        }
        MouseArea {
            id: impMa
            anchors.fill: parent
            enabled: root.canImport
            onClicked: root.importPasswordsClicked()
        }
    }
}
