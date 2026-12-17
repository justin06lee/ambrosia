import QtQuick
import Ambrosia

// Finder Preview Options row ("Show Quick Actions"), pixel-matched to
// macOS 26 Finder's PreviewOptionsWindow.nib (200×41 pt).
Rectangle {
    id: root

    implicitWidth: 200
    implicitHeight: 41
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool showQuickActions: true
    property string label: "Show Quick Actions"

    signal toggled(bool checked)

    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color checkedFill: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color uncheckedFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#262626"

    // Horizontal NSBox separator (y=3.5, 1 pt)
    Rectangle {
        x: 0; y: 3.5; width: root.width; height: 1
        color: root.sepColor
    }

    // Regular checkbox (x=0, y=25, 16×16, r=5)
    Item {
        x: 0; y: 25; width: root.width; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 5
            color: root.showQuickActions ? root.checkedFill : root.uncheckedFill

            Canvas {
                anchors.fill: parent
                visible: root.showQuickActions
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = "#ffffff";
                    ctx.lineWidth = 2.0;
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
            x: 22.5; y: 0; height: 16
            text: root.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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
