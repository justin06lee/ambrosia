import QtQuick
import Ambrosia

// Mail Server Settings > Advanced Server Settings sheet, pixel-matched to
// macOS 27.3's PreferencesWindow.storyboardc/AdvancedServerSettings (470×132 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property var certificates: [""]
    property int currentCertificate: 0
    property bool allowInsecureAuth: true

    signal accepted()

    implicitWidth: 469.5
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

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
        radius: 7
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
            id: certChev
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            property color ink: root.dark ? "#d8d8d8" : "#262626"
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5);
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5);
                ctx.stroke();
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
            radius: 4.5
            color: root.allowInsecureAuth
                 ? (root.activeControls ? (root.dark ? "#0d7eff" : "#0078fb") : (root.dark ? "#434141" : "#dbdbdb"))
                 : (root.dark ? "#393838" : "#e6e6e6")
            Canvas {
                visible: root.allowInsecureAuth
                anchors.fill: parent
                property color ink: root.activeControls ? "#ffffff" : (root.dark ? "#e3e2e2" : "#212121")
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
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
        radius: 7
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
