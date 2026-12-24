import QtQuick
import Ambrosia

// Finder Get Info More Info Section (InfoWindowMoreInfoView.nib, 265x47).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 47
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool expanded: false
    property string keyLabel: "Spotlight:"
    property string metadataValue: "Metadata Value"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color chevronColor: dk ? "#9c9b9b" : "#7f7f7f"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Item {
        x: 0
        y: 0
        width: parent.width
        height: 16

        Canvas {
            x: 7
            y: 3
            width: 13
            height: 13
            property color ink: root.chevronColor
            property bool isOpen: root.expanded
            onInkChanged: requestPaint()
            onIsOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                if (isOpen) {
                    ctx.moveTo(3.2, 4.8);
                    ctx.lineTo(6.5, 8.4);
                    ctx.lineTo(9.8, 4.8);
                } else {
                    ctx.moveTo(4.8, 3.2);
                    ctx.lineTo(8.4, 6.5);
                    ctx.lineTo(4.8, 9.8);
                }
                ctx.stroke();
            }
        }

        Text {
            x: 22
            y: 2.5
            width: 80
            height: 14
            text: "More Info:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 10
        y: 24
        width: 52.5
        height: 14
        text: root.keyLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 67
        y: 24
        width: 186
        height: 14
        text: root.metadataValue
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 0
        y: 45.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }
}
