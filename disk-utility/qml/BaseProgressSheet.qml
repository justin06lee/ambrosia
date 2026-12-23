import QtQuick
import Ambrosia

// Disk Utility base operation progress sheet, pixel-matched to macOS 27.3's
// SUBaseProgressSheet.nib (475×182 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string sheetTitle: matchNib ? "<DNL>Sheet Title" : "Operation in Progress"
    property string sheetInfo: matchNib ? "<DNL> Sheet Info" : ""
    property string statusHeading: matchNib ? "<DNL> Status Heading" : "Status"
    property string statusText: matchNib ? "<DNL> Status" : "Preparing…"
    property real progress: 0.0
    property bool detailsExpanded: false

    signal done()
    signal toggleDetails()

    width: 475
    height: 182
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
        color: root.dark ? "#3d3b3b" : "#dfdfdf"
        clip: true

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.dark ? "#353333" : "#f0f0f0"
        }

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 4
            color: root.progress > 0 ? (Theme.accentName === "blue" ? (root.dark ? "#0a84ff" : "#007aff") : Theme.accent.bg) : "#aaaaaa"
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
                if (!ctx) return;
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
