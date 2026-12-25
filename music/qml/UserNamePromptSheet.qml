import QtQuick
import Ambrosia

// Music username-only prompt sheet, pixel-matched to macOS 27.3's
// PromptForPasswordOnlyUserName.nib (473×147 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string heading: ""
    property string detail: ""
    property string userName: ""

    signal helpClicked()
    signal otherClicked()
    signal cancelled()
    signal accepted(string name)

    width: 473
    height: 147
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color accentBlue: "#017aff"

    Canvas {
        x: 17
        y: 16
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#48b6ee";
            c.beginPath(); c.roundedRect(0.5, 7.5, 24, 12, 3.5, 3.5); c.fill();
            c.beginPath(); c.roundedRect(0.5, 11.5, 63, 47, 5, 5); c.fill();
            const g = c.createLinearGradient(0, 16.5, 0, 58.5);
            g.addColorStop(0, "#6ed2fb");
            g.addColorStop(1, "#3baee9");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(0.5, 16.5, 63, 42, 5, 5); c.fill();
        }
    }

    Text {
        visible: root.heading.length > 0
        x: 103
        y: 16
        width: 350
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.detail.length > 0
        x: 103
        y: 40
        width: 350
        text: root.detail
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 141.5 - implicitWidth
        y: 68.5
        text: "Name:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 151.5
        y: 63
        width: 302.5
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
            text: root.userName
            onTextEdited: root.userName = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 20
        y: 103
        width: 24
        height: 24
        radius: 12
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 103
        y: 103
        width: 58.5
        height: 24
        radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Other"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.otherClicked() }
    }

    Rectangle {
        x: 292.5
        y: 103
        width: 66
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 379
        y: 103
        width: 74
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
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.userName) }
    }
}
