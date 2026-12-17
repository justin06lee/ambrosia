import QtQuick
import Ambrosia

// Certificate Assistant Destination Keychain pane (DestKeychain, 418x325).
// Pixel-matched against macOS 26 Certificate Assistant.app (DestKeychain.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var keychains: ["login", "System"]
    property int keychainIndex: 0
    property bool trustEnabled: false
    property bool trustChecked: false

    signal learnMoreClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color disCheckFill: dark ? "#292929" : "#e9e9e9"
    readonly property color disCheckText: dark ? "#565656" : "#b6b6b6"

    Text {
        x: 14
        y: 11
        width: 391
        wrapMode: Text.WordWrap
        text: "Please specify a keychain where the certificate will be stored."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Text {
        x: 32
        y: 62
        width: 62.5
        horizontalAlignment: Text.AlignRight
        text: "Keychain:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 98.5
        y: 61
        width: 166
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.keychainIndex >= 0 && root.keychainIndex < root.keychains.length
                  ? root.keychains[root.keychainIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
            elide: Text.ElideRight
        }

        Canvas {
            id: chev
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint(); }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: if (root.keychains.length > 0) root.keychainIndex = (root.keychainIndex + 1) % root.keychains.length
        }
    }

    Item {
        x: 33
        y: 103
        width: 342
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.trustEnabled ? (root.trustChecked ? Theme.accent : root.btnFill) : root.disCheckFill
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "On this machine, trust certificates signed by this CA"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.trustEnabled ? root.labelText : root.disCheckText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.trustEnabled
            onClicked: root.trustChecked = !root.trustChecked
        }
    }

    Rectangle {
        x: 16
        y: 281
        width: 103
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Learn More…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.learnMoreClicked() }
    }
}
