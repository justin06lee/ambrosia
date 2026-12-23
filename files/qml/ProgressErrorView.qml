import QtQuick
import Ambrosia

// Inline file-operation conflict/error banner inside ProgressWindow, pixel-matched
// to macOS 27.3 Finder's ProgressErrorView.nib (399×81 pt).
Rectangle {
    id: root

    implicitWidth: 399
    implicitHeight: 81
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: ""
    property string iconSource: ""
    property bool applyToAll: false
    property string button1Label: ""
    property string button2Label: ""
    property string button3Label: ""
    property bool showApplyToAll: true

    signal buttonClicked(int index)

    readonly property color checkFill: applyToAll
        ? (dark ? "#434141" : "#dbdbdb")
        : (dark ? "#393838" : "#e6e6e6")
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"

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
        wrapMode: Text.WordWrap
        elide: Text.ElideRight
    }

    // Small checkbox "Apply to All" (x=12, y=52, 14×14, r=4)
    Item {
        x: 12; y: 52; width: 88; height: 14
        visible: root.showApplyToAll

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.applyToAll
                property color ink: root.checkInk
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
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyToAll = !root.applyToAll
        }
    }

    // Three small action buttons (x=113, 207, 301; y=49; 86×20; r=5)
    Repeater {
        model: [
            { x: 113, label: root.button1Label, idx: 0 },
            { x: 207, label: root.button2Label, idx: 1 },
            { x: 301, label: root.button3Label, idx: 2 }
        ]
        delegate: Rectangle {
            required property var modelData
            x: modelData.x; y: 49; width: 86; height: 20; radius: 5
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
