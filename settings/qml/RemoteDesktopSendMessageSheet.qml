import QtQuick
import Ambrosia

// Remote Desktop Send Message sheet (Remote Desktop Message UIAgent, 409x221).
// Pixel-matched against macOS 27.3 Remote Desktop Message.app (UIAgent.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 409
    implicitHeight: 221
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var recipients: [" "]
    property int recipientIndex: 0
    property string lastAccess: ""
    property string messageText: ""

    signal cancelled()
    signal sendClicked(int recipientIndex, string messageText)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 18
        y: 17
        width: 113
        horizontalAlignment: Text.AlignRight
        text: "Send message to:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 137
        y: 16
        width: 252
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.recipientIndex >= 0 && root.recipientIndex < root.recipients.length
                  ? root.recipients[root.recipientIndex] : ""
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
                if (!ctx) return;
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
            onClicked: if (root.recipients.length > 0) root.recipientIndex = (root.recipientIndex + 1) % root.recipients.length
        }
    }

    Text {
        x: 51
        y: 46
        width: 80
        horizontalAlignment: Text.AlignRight
        text: "Last access:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Text {
        x: 135
        y: 46
        width: 256
        text: root.lastAccess
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Text {
        x: 68
        y: 79
        width: 63
        horizontalAlignment: Text.AlignRight
        text: "Message:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (137, 78, 252x86)
    Rectangle {
        x: 136
        y: 77
        width: 254
        height: 88
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.Wrap
            text: root.messageText
            onTextChanged: root.messageText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 256
        y: 177
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 334
        y: 177
        width: 55
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.sendClicked(root.recipientIndex, root.messageText) }
    }
}
