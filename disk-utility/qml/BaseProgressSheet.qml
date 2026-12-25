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
    color: dark ? "#272727" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3e3e3e" : "#efefef"

    Text {
        x: 92
        y: 20.5
        width: 363
        text: root.sheetTitle
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 44.5
        width: 363
        text: root.sheetInfo
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 92
        y: 72
        width: 363
        height: 8
        radius: 4
        color: root.dark ? "#474747" : "#e5e5e5"
        clip: true

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.dark ? "#3e3e3e" : "#f3f3f3"
        }

        Item {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(parent.width * root.progress)))
            height: parent.height
            clip: true
            Rectangle {
                width: Math.max(8, parent.width)
                height: parent.height
                radius: 4
                color: root.progress > 0 ? (Theme.accentName === "blue" ? (root.dark ? "#0a84ff" : "#007aff") : Theme.accent.bg) : "#aaaaaa"
            }
        }
    }

    Text {
        x: 92
        y: 94.5
        width: 363
        text: root.statusHeading
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 112
        width: 363
        text: root.statusText
        textFormat: Text.PlainText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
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
            property color ink: root.dark ? "#9a9a9a" : "#666666"
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(5.0, 3.0);
                ctx.lineTo(8.5, 6.5);
                ctx.lineTo(5.0, 10.0);
                ctx.stroke();
            }
        }

        Text {
            x: 21
            y: 1.5
            text: "Show Details"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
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
            anchors.verticalCenterOffset: 0.5
            text: "Done"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.done()
        }
    }
}
