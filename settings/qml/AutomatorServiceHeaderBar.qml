import QtQuick
import Ambrosia

// Automator Quick Action / Service Workflow Header Bar (Automator.framework/AMServiceWorkflowHeaderView.nib, 578x107).
// Pixel-matched against macOS 27.3 Golden Gate Automator.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 578
    implicitHeight: 107
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string receivesLabel: ""
    property string applicationLabel: ""
    property var inputModes: ["only [fill in]", "as arguments"]
    property int inputModeIndex: 0
    property bool outputReplacesSelection: false
    property var imageItems: ["Item 1", "Action", "Document"]
    property int imageIndex: 0
    property var colorItems: ["Item 1", "Blue", "Graphite"]
    property int colorIndex: 0

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SmallPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 10
            y: 0
            width: parent.width - 28
            height: parent.height
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 17
            y: 4
            width: 11
            height: 12
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.3;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 4.4);
                ctx.lineTo(5.5, 1.8);
                ctx.lineTo(8.2, 4.4);
                ctx.moveTo(2.8, 7.6);
                ctx.lineTo(5.5, 10.2);
                ctx.lineTo(8.2, 7.6);
                ctx.stroke();
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Row 1: Workflow receives selected [popup] in [popup]
    Text {
        x: 0
        y: 5
        width: 146
        height: 14
        text: "Workflow receives selected"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 154
        y: 2
        width: 140
        label: root.receivesLabel
    }

    Text {
        x: 302
        y: 5
        width: 14
        height: 14
        text: "in"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 319.5
        y: 2
        width: 200
        label: root.applicationLabel
    }

    // Row 2: Input is [only [fill in]] [ ] Output replaces selected text
    Text {
        x: 0
        y: 33
        width: 146
        height: 14
        text: "Input is"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 154
        y: 30
        width: 140
        label: root.inputModes[root.inputModeIndex] || ""
        onClicked: root.inputModeIndex = (root.inputModeIndex + 1) % root.inputModes.length
    }

    Item {
        x: 308
        y: 33
        width: 185
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: root.outputReplacesSelection ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.outputReplacesSelection
                property color ink: root.textControl
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.7, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 19
            y: 0
            width: 166
            height: 14
            text: "Output replaces selected text"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.outputReplacesSelection = !root.outputReplacesSelection
        }
    }

    // Row 3: Image [Item 1]
    Text {
        x: 0
        y: 61
        width: 146
        height: 14
        text: "Image"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 154
        y: 58
        width: 140
        label: root.imageItems[root.imageIndex] || ""
        onClicked: root.imageIndex = (root.imageIndex + 1) % root.imageItems.length
    }

    // Row 4: Color [Item 1]
    Text {
        x: 0
        y: 87
        width: 146
        height: 14
        text: "Color"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 154
        y: 84
        width: 140
        label: root.colorItems[root.colorIndex] || ""
        onClicked: root.colorIndex = (root.colorIndex + 1) % root.colorItems.length
    }
}
