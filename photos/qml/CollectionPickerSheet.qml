import QtQuick
import Ambrosia

// Photos "Add X Photos to Item" collection picker sheet, pixel-matched to
// macOS 27.3's IPXCollectionPicker.nib (418×169 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "Add X Photos to Item"
    property string itemLabel: "Item:"
    property string nameLabel: "Item Name:"
    property var items: ["Item 1", "Item 2", "Item 3"]
    property int currentIndex: 0
    property string itemName: ""

    signal accepted(int index, string name)
    signal cancelled()

    implicitWidth: 418
    implicitHeight: 169
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 25
        y: 20.5
        width: 370
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 119 - implicitWidth
        y: 56.5
        text: root.itemLabel
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: popupBtn
        x: 127.5
        y: 52
        width: 220.5
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.items[root.currentIndex] || ""
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20
            y: 4.5
            width: 12
            height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0);
                ctx.lineTo(6.0, 2.8);
                ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4);
                ctx.lineTo(6.0, 12.6);
                ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.currentIndex = (root.currentIndex + 1) % Math.max(1, root.items.length)
        }
    }

    Text {
        x: 119.5 - implicitWidth
        y: 89.5
        text: root.nameLabel
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 126.5
        y: 85
        width: 222.5
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.itemName
            onTextEdited: root.itemName = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 254
        y: 125
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 332
        y: 125
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.currentIndex, root.itemName)
        }
    }
}
