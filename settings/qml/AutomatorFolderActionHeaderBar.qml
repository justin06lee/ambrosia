import QtQuick
import Ambrosia

// Automator Folder Action Workflow Header Bar (Automator.framework/AMFolderActionWorkflowHeaderView.nib, 434x24).
// Pixel-matched against macOS 27.3 Golden Gate Automator.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 434
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string folderLabel: ""

    signal chooseFolderClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 2
        y: 5
        width: 256
        height: 14
        text: "Folder Action receives files and folders added to"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 264
        y: 2
        width: 168
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 10
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.folderLabel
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
            onClicked: root.chooseFolderClicked()
        }
    }
}
