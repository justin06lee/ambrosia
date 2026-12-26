import QtQuick
import Ambrosia

// Inline file-operation conflict/error banner inside ProgressWindow, pixel-matched
// to macOS 27.3 Finder's ProgressErrorView.nib (399×81 pt).
Rectangle {
    id: root

    implicitWidth: 399
    implicitHeight: 79
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string message: ""
    property string iconSource: ""
    property bool applyToAll: false
    property string button1Label: ""
    property string button2Label: ""
    property string button3Label: ""
    property bool showApplyToAll: true

    signal buttonClicked(int index)

    readonly property color checkFill: applyToAll
        ? (activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2"))
        : (dark ? "#403f3f" : "#ebebeb")
    readonly property color checkTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color checkInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    Image {
        x: 18; y: 8; width: 32; height: 32
        visible: root.iconSource.length > 0
        source: root.iconSource
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
    }

    Text {
        x: 60; y: 8; width: 325; height: 30
        visible: root.message.length > 0
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
        elide: Text.ElideRight
    }

    // Small checkbox "Apply to All" (x=12, y=height-23, 14×14, r=4)
    Item {
        x: 12; y: root.height - 23; width: 88; height: 14
        visible: root.showApplyToAll

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.applyToAll
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.5, 7.2);
                    ctx.lineTo(6.0, 9.8);
                    ctx.lineTo(10.6, 4.4);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 18; y: 0; height: 14
            text: "Apply to All"
            color: root.checkInk
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyToAll = !root.applyToAll
        }
    }

    // Three small action buttons (86×20, r=5, right-aligned to match macOS 27.3)
    Repeater {
        model: [
            { xOff: 286, label: root.button1Label, idx: 0 },
            { xOff: 192, label: root.button2Label, idx: 1 },
            { xOff: 98, label: root.button3Label, idx: 2 }
        ]
        delegate: Rectangle {
            required property var modelData
            x: root.width - modelData.xOff; y: root.height - 32; width: 86; height: 20; radius: 5
            color: root.btnFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: modelData.label
                visible: modelData.label.length > 0
                color: root.btnInk
                font.family: Theme.uiFont; font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.buttonClicked(modelData.idx)
            }
        }
    }
}
