import QtQuick
import Ambrosia

// Mail IMAP Account > Advanced IMAP Settings sheet, pixel-matched to
// macOS 26's PreferencesWindow.storyboardc/IMAPAdvancedServerSettings (470×165 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string imapPathPrefix: ""
    property var certificates: [""]
    property int currentCertificate: 0
    property bool allowInsecureAuth: false

    signal accepted()

    width: 470
    height: 165
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    Text {
        x: 20
        y: 24
        text: "IMAP Path Prefix:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 131.5
        y: 19
        width: 319.5
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.imapPathPrefix
            onTextEdited: root.imapPathPrefix = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Text {
        x: 20
        y: 68
        text: "TLS Certificate:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 123
        y: 64
        width: 327
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.certificates[root.currentCertificate] || ""
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#262626";
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5);
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.currentCertificate = (root.currentCertificate + 1) % Math.max(1, root.certificates.length)
        }
    }

    Item {
        x: 20
        y: 96
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.allowInsecureAuth
                 ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                 : (root.dark ? "#343434" : "#dedede")
            Canvas {
                visible: root.allowInsecureAuth
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = root.dark ? "#e1e1e1" : "#1f1f1f";
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Allow insecure authentication"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowInsecureAuth = !root.allowInsecureAuth
        }
    }

    Rectangle {
        x: 407.5
        y: 126.5
        width: 42.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
