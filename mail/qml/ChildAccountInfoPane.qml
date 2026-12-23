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
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool accountEnabled: true
    property bool controlEnabled: true
    property bool busy: false
    property string statusText: "Enabling"

    signal toggled(bool enabled)

    readonly property color checkFill: controlEnabled
        ? (accountEnabled
            ? (activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb"))
            : (dark ? "#393838" : "#e6e6e6"))
        : (accountEnabled ? (dark ? "#343232" : "#ececec") : (dark ? "#2f2d2d" : "#f3f3f3"))
    readonly property color checkInk: controlEnabled
        ? (dark ? "#e5e5e5" : "#303030")
        : (dark ? "#6f6e6e" : "#9a9a9a")
    readonly property color tickInk: controlEnabled
        ? (activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121"))
        : checkInk

    // Small checkbox "Enable this account" (x=107, y=20, 14×14, r=4)
    Item {
        x: 107; y: 20; width: 130; height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.checkFill

            Canvas {
                anchors.fill: parent
                visible: root.accountEnabled
                property color ink: root.tickInk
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

    Canvas {
        visible: root.busy
        x: 107; y: 42; width: 16; height: 16
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.lineCap = "round";
            ctx.lineWidth = 1.6;
            for (var i = 0; i < 8; i++) {
                var ang = (i * Math.PI) / 4.0 - Math.PI / 2.0;
                var alpha = 0.25 + 0.55 * (i / 7.0);
                ctx.strokeStyle = isDark ? ("rgba(220,220,220," + alpha + ")") : ("rgba(60,60,60," + alpha + ")");
                ctx.beginPath();
                ctx.moveTo(8 + Math.cos(ang) * 3.8, 8 + Math.sin(ang) * 3.8);
                ctx.lineTo(8 + Math.cos(ang) * 7.0, 8 + Math.sin(ang) * 7.0);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 129; y: 43; height: 14
        visible: root.busy
        text: root.statusText
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
