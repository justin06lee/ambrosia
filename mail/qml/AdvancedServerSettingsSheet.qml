import QtQuick
import Ambrosia

// Mail Server Settings > Advanced Server Settings sheet, pixel-matched to
// macOS 27.3's PreferencesWindow.storyboardc/AdvancedServerSettings (470×132 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var certificates: [""]
    property int currentCertificate: 0
    property bool allowInsecureAuth: false

    signal accepted()

    width: 470
    height: 132
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"

    Text {
        x: 20
        y: 24
        text: "TLS Certificate:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 122.5
        y: 20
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
        y: 52
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.allowInsecureAuth
                 ? (root.dark ? "#4c4b4b" : "#e2e2e2")
                 : (root.dark ? "#403f3f" : "#ebebeb")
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
        x: 407
        y: 88
        width: 42.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
