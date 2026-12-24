import QtQuick
import Ambrosia

// Mail parent account Outgoing Mail Account (SMTP) selector pane, pixel-matched to
// macOS 27.3 Mail's PreferencesWindow.storyboardc ParentAccountServerSettingsController (450×279 pt).
Rectangle {
    id: root

    implicitWidth: 450
    implicitHeight: 279
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string label: "Outgoing Mail Account:"
    property string selectedAccount: ""

    signal accountClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 18; y: 23.5; width: 123.5; height: 14
        text: root.label
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Small pop-up button (x=151, y=20, w=279, h=20, r=5)
    Rectangle {
        x: 151; y: 20; width: 279; height: 20; radius: 5
        color: root.popFill

        Text {
            x: 8; width: parent.width - 24; height: parent.height
            text: root.selectedAccount
            visible: root.selectedAccount.length > 0
            color: root.popInk
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 17; y: 3; width: 14; height: 14
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.5, 5.5); ctx.lineTo(7.0, 3.0); ctx.lineTo(9.5, 5.5);
                ctx.moveTo(4.5, 8.5); ctx.lineTo(7.0, 11.0); ctx.lineTo(9.5, 8.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accountClicked()
        }
    }
}
