import QtQuick
import Ambrosia

// Calendar Exchange mailbox lookup email prompt sheet, pixel-matched to
// macOS 27.3's GetExchangeMailboxErrorPanel.nib (464×144 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property string heading: ""
    property string detail: ""
    property string emailAddress: ""

    signal accepted(string email)
    signal cancelled()

    readonly property bool hasHeader: heading.length > 0 || detail.length > 0
    readonly property int yOff: hasHeader ? 30 : 0

    implicitWidth: 464
    implicitHeight: hasHeader ? 174 : 144
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color accentBlue: "#017aff"

    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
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
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.detail.length > 0
        x: 102
        y: 60
        width: 342
        text: root.detail
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 102.5
        y: 70.5 + root.yOff
        text: "Email address:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 197
        y: 65 + root.yOff
        width: 248
        height: 26
        radius: 7
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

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
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 288
        y: 100 + root.yOff
        width: 72
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 372
        y: 100 + root.yOff
        width: 72
        height: 24
        radius: 7
        color: root.activeControls ? root.accentBlue : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.activeControls ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.emailAddress)
        }
    }
}
