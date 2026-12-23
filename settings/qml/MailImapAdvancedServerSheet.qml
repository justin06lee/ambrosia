// macOS 27.3 Golden Gate Mail IMAP Advanced Server Settings sheet — pixel-matched to
// Mail.app PreferencesWindow.storyboardc IMAPAdvancedServerSettings (470x176) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 470
    implicitHeight: 176
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string imapPathPrefix: ""
    property string tlsCertificate: ""
    property var certificates: ["None"]
    property bool allowInsecureAuth: true

    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 24
        width: 108.5
        height: 16
        text: "IMAP Path Prefix:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // IMAP Path Prefix text field (132.5,20 317x24 -> outer 1pt border 131.5,19 319x26, r: 7)
    Rectangle {
        x: 131.5
        y: 19
        width: 319
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 16
            text: root.imapPathPrefix
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.imapPathPrefix = text
        }
    }

    Text {
        x: 20
        y: 68
        width: 98.5
        height: 16
        text: "TLS Certificate:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // TLS Certificate NSPopUpButton (122.5,64 327x24, r: 6)
    Rectangle {
        x: 122.5
        y: 64
        width: 327
        height: 24
        radius: 6
        color: imapTlsMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 8
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.tlsCertificate
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: imapTlsChevron
            x: parent.width - 18
            y: 5
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2)
                ctx.lineTo(6.0, 2.4)
                ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8)
                ctx.lineTo(6.0, 11.6)
                ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { imapTlsChevron.requestPaint() }
            }
        }

        MouseArea {
            id: imapTlsMa
            anchors.fill: parent
            onClicked: {
                var idx = root.certificates.indexOf(root.tlsCertificate)
                root.tlsCertificate = root.certificates[(idx + 1) % root.certificates.length]
            }
        }
    }

    // Allow insecure authentication checkbox (20,96 16x16)
    Item {
        x: 20
        y: 96
        width: 429.5
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.allowInsecureAuth ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: imapCbMark
                anchors.fill: parent
                visible: root.allowInsecureAuth
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.0)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { imapCbMark.requestPaint() }
                    function onAllowInsecureAuthChanged() { imapCbMark.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Allow insecure authentication"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowInsecureAuth = !root.allowInsecureAuth
        }
    }

    // OK button (407,132 42.5x24, r: 6)
    Rectangle {
        x: 407
        y: 132
        width: 42.5
        height: 24
        radius: 6
        color: imapOkMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: imapOkMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
