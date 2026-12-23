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

    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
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
        x: 103
        y: 16
        width: 350
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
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
        renderType: Text.NativeRendering
    }

    Text {
        x: 142.5 - implicitWidth
        y: 68
        text: "Name:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 151.5
        y: 63
        width: 302.5
        height: 26
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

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
            text: "?"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 103
        y: 103
        width: 58.5
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Other"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.otherClicked() }
    }

    Rectangle {
        x: 301
        y: 103
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 379
        y: 103
        width: 74
        height: 24
        radius: 6
        color: root.activeControls ? root.accentBlue : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.activeControls ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.userName) }
    }
}
