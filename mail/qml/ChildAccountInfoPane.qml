import QtQuick
import Ambrosia

// Mail child account information toggle pane, pixel-matched to macOS 27.3 Mail's
// PreferencesWindow.storyboardc NoEmailChildAccountInformationController (335×300 pt).
Rectangle {
    id: root

    implicitWidth: 335
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property bool accountEnabled: false
    property bool controlEnabled: false
    property bool busy: false
    property string statusText: "Enabling"

    signal toggled(bool enabled)

    readonly property color checkFill: controlEnabled
        ? (accountEnabled ? (Theme.dark ? "#0d7eff" : "#0078fb") : (Theme.dark ? "#403f3f" : "#ebebeb"))
        : (accountEnabled ? (Theme.dark ? "#3a3939" : "#f0f0f0") : (Theme.dark ? "#343232" : "#f5f5f5"))
    readonly property color checkInk: controlEnabled
        ? (Theme.dark ? "#e5e5e5" : "#303030")
        : (Theme.dark ? "#6f6e6e" : "#9a9a9a")

    // Small checkbox "Enable this account" (x=107, y=20, 14×14, r=4)
    Item {
        x: 107; y: 20; width: 130; height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.accountEnabled
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = root.controlEnabled ? "#ffffff" : root.checkInk;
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
            text: "Enable this account"
            color: root.checkInk
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.controlEnabled
            cursorShape: root.controlEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                root.accountEnabled = !root.accountEnabled;
                root.toggled(root.accountEnabled);
            }
        }
    }

    Text {
        x: 129; y: 43; height: 14
        visible: root.busy
        text: root.statusText
        color: Theme.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
