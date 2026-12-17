import QtQuick
import Ambrosia

// Calendar Exchange mailbox lookup email prompt sheet, pixel-matched to
// macOS 26's GetExchangeMailboxErrorPanel.nib (464×144 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: ""
    property string detail: ""
    property string emailAddress: ""

    signal accepted(string email)
    signal cancelled()

    width: 464
    height: 144
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#48b6ee";
            c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
            c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
            const g = c.createLinearGradient(0, 17, 0, 56);
            g.addColorStop(0, "#6ed2fb");
            g.addColorStop(1, "#3baee9");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
        }
    }

    Text {
        visible: root.heading.length > 0
        x: 102
        y: 20
        width: 342
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.detail.length > 0
        x: 102
        y: 44
        width: 342
        text: root.detail
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Text {
        x: 102
        y: 70
        text: "Email address:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 197
        y: 65
        width: 248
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
            text: root.emailAddress
            onTextEdited: root.emailAddress = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 288
        y: 100
        width: 72
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 372
        y: 100
        width: 72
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

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.emailAddress)
        }
    }
}
