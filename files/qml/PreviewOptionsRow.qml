import QtQuick
import Ambrosia

// Finder Preview Options row ("Show Quick Actions"), pixel-matched to
// macOS 27.3 Finder's PreviewOptionsWindow.nib (200×41 pt).
Rectangle {
    id: root

    implicitWidth: 200
    implicitHeight: 41
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool showQuickActions: true
    property string label: "Show Quick Actions"

    signal toggled(bool checked)

    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color checkedFill: activeControls
        ? (dark ? "#067eff" : "#0078f9")
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color uncheckedFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"

    // Horizontal NSBox separator (y=3.5, 1 pt)
    Rectangle {
        x: 0; y: 3.5; width: root.width; height: 1
        color: root.sepColor
    }

    // Regular checkbox (x=0, y=25, 16×16, r=4.5)
    Item {
        x: 0; y: 25; width: root.width; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showQuickActions ? root.checkedFill : root.uncheckedFill

            Canvas {
                anchors.fill: parent
                visible: root.showQuickActions
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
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
            x: 22; y: 0.5; height: 16
            text: root.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.letterSpacing: -0.15
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showQuickActions = !root.showQuickActions;
                root.toggled(root.showQuickActions);
            }
        }
    }
}
