import QtQuick
import Ambrosia

// Disk Utility base operation progress sheet, pixel-matched to macOS 27.3's
// SUBaseProgressSheet.nib (475×182 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string sheetTitle: "<DNL>Sheet Title"
    property string sheetInfo: "<DNL> Sheet Info"
    property string statusHeading: "<DNL> Status Heading"
    property string statusText: "<DNL> Status"
    property real progress: 0.0
    property bool detailsExpanded: false

    signal done()
    signal toggleDetails()

    width: 475
    height: 182
    color: dark ? "#272727" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3e3e3e" : "#efefef"

    Text {
        x: 92
        y: 20
        width: 363
        text: root.sheetTitle
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 44
        width: 363
        text: root.sheetInfo
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 92
        y: 72
        width: 363
        height: 8
        radius: 4
        color: root.dark ? "#3e3e3e" : "#f3f3f3"
        border.width: 0.5
        border.color: root.dark ? "#474747" : "#e5e5e5"
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 4
            color: root.progress > 0 ? (root.dark ? "#0a84ff" : "#007aff") : (root.dark ? "#b2b2b2" : "#b8b8b8")
        }
    }

    Text {
        x: 92
        y: 94
        width: 363
        text: root.statusHeading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 112
        width: 363
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Item {
        x: 20
        y: 141
        width: 100
        height: 16

        Canvas {
            id: baseChev
            x: 0
            y: 2
            width: 13
            height: 13
            rotation: root.detailsExpanded ? 90 : 0
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#9a9a9a" : "#666666";
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.5, 3);
                ctx.lineTo(8.5, 6.5);
                ctx.lineTo(4.5, 10);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { baseChev.requestPaint(); }
            }
        }

        Text {
            x: 21
            y: 1
            text: "Show Details"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.detailsExpanded = !root.detailsExpanded;
                root.toggleDetails();
            }
        }
    }

    Rectangle {
        x: 385
        y: 138
        width: 70
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.done()
        }
    }
}
