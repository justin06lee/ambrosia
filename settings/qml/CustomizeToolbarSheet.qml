import QtQuick
import Ambrosia

// AppKit Customize Toolbar Configuration Sheet (AppKit.framework/NSToolbarConfigPanel.nib, 615x350).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 615
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string palettePrompt: "Message Text (Placeholder: DO NOT LOCALIZE)"
    property string defaultSetPrompt: "Message Text (Placeholder: DO NOT LOCALIZE)"
    property var showModes: ["Icon and Text", "Icon Only", "Text Only"]
    property int showModeIndex: 0
    property bool useSmallSize: false

    signal doneClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dk ? "#fafafa" : "#060606"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Palette heading (28, 17)
    Text {
        x: 28
        y: 17
        width: 559
        height: 16
        text: root.palettePrompt
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Default set heading (28, 163)
    Text {
        x: 28
        y: 163
        width: 559
        height: 16
        text: root.defaultSetPrompt
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Default toolbar set box (28, 195, 559x78, r=10)
    Rectangle {
        x: 28
        y: 195
        width: 559
        height: 78
        radius: 10
        color: root.boxFill
    }

    // Horizontal divider (28, 288.5, 559x1)
    Rectangle {
        x: 28
        y: 288.5
        width: 559
        height: 1
        color: root.ruleColor
    }

    // Footer bar: Show [Icon and Text] [ ] Use small size ... [Done]
    Text {
        x: 28
        y: 310
        width: 36
        height: 16
        text: "Show"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 69.5
        y: 306
        width: 128.5
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 34
            height: parent.height
            text: root.showModes[root.showModeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20
            y: 5
            width: 12
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.0, 5.2);
                ctx.lineTo(6.0, 2.2);
                ctx.lineTo(9.0, 5.2);
                ctx.moveTo(3.0, 8.8);
                ctx.lineTo(6.0, 11.8);
                ctx.lineTo(9.0, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showModeIndex = (root.showModeIndex + 1) % root.showModes.length
        }
    }

    Item {
        x: 206
        y: 310
        width: 115
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useSmallSize ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.useSmallSize
                property color ink: root.textControl
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 93
            height: 16
            text: "Use small size"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.useSmallSize = !root.useSmallSize
        }
    }

    Rectangle {
        x: 515
        y: 306
        width: 72
        height: 24
        radius: 6
        color: doneMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}
