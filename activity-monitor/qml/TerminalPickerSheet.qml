import QtQuick
import Ambrosia

// Terminal.app Generic Picker sheet (TTGenericPickerPanel, 360x122).
// Pixel-matched against macOS 26 Terminal.app (TTGenericPickerPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 360
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string promptLabel: "Choose:"
    property var items: ["No Value"]
    property int selectedIndex: 0
    property string acceptText: "Open"

    signal cancelled()
    signal accepted(int index)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 20
        y: 20
        text: root.promptLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
    }

    // PopUpButton (20, 42, 320x24)
    Rectangle {
        x: 20
        y: 42
        width: 320
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.items.length > 0 ? root.items[Math.min(root.selectedIndex, root.items.length - 1)] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            x: 301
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
                function onDarkChanged() { parent.requestPaint(); }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: if (root.items.length > 0) root.selectedIndex = (root.selectedIndex + 1) % root.items.length
        }
    }

    // Cancel (196, 78, 66x24)
    Rectangle {
        x: 196
        y: 78
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Open (274, 78, 66x24)
    Rectangle {
        x: 274
        y: 78
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.acceptText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.selectedIndex)
        }
    }
}
