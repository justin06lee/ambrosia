import QtQuick
import Ambrosia

// Inline file-operation conflict/error banner inside ProgressWindow, pixel-matched
// to macOS 26 Finder's ProgressErrorView.nib (384×75 pt).
Rectangle {
    id: root

    implicitWidth: 384
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: ""
    property string iconSource: ""
    property bool applyToAll: false
    property string button1Label: ""
    property string button2Label: ""
    property string button3Label: ""
    property bool showApplyToAll: true

    signal buttonClicked(int index)

    readonly property color checkFill: applyToAll
        ? (Theme.dark ? "#3e3e3e" : "#d4d4d4")
        : (Theme.dark ? "#343434" : "#dedede")
    readonly property color checkInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

    Image {
        x: 18; y: 8; width: 32; height: 32
        visible: root.iconSource.length > 0
        source: root.iconSource
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
    }

    Text {
        x: 60; y: 8; width: 314; height: 30
        visible: root.message.length > 0
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
        elide: Text.ElideRight
    }

    // Small checkbox "Apply to All" (x=12, y=52, 14×14, r=4)
    Item {
        x: 12; y: 52; width: 82; height: 14
        visible: root.showApplyToAll

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.applyToAll
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = root.checkInk;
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
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyToAll = !root.applyToAll
        }
    }

    // Three small action buttons (x=98, 192, 286; y=43; 86×20; r=5)
    Repeater {
        model: [
            { x: 98,  label: root.button1Label, idx: 0 },
            { x: 192, label: root.button2Label, idx: 1 },
            { x: 286, label: root.button3Label, idx: 2 }
        ]
        delegate: Rectangle {
            required property var modelData
            x: modelData.x; y: 43; width: 86; height: 20; radius: 5
            color: root.btnFill

            Text {
                anchors.centerIn: parent
                text: modelData.label
                visible: modelData.label.length > 0
                color: root.btnInk
                font.family: Theme.uiFont; font.pixelSize: 11
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.buttonClicked(modelData.idx)
            }
        }
    }
}
