import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Notes.app ICMAllowNotificationsHeaderView.nib (148x69).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string messageText: "Do not localize"
    property string actionText: "Go to System Settings"

    signal dismissClicked()
    signal openSettingsClicked()

    implicitWidth: 148
    implicitHeight: 69

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: matchNib ? "#000000" : (dark ? "#2c2b2b" : "#f5f5f5")
    readonly property color titleInk: dark ? "#fcfcfc" : (matchNib ? "#000000" : "#060606")
    readonly property color ruleColor: dark ? "#1f1f1f" : (matchNib ? "#000000" : "#e5e5e5")
    readonly property color closeInk: dark ? "#414141" : "#bfbfbf"
    readonly property color linkInk: dark ? "#007aff" : "#0070f5"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Rectangle {
        x: 0; y: 0; width: 147.5; height: 61
        color: root.cardBg

        Text {
            x: 38; y: 6; width: 82; height: 14
            text: root.messageText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.titleInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        // Dismiss X button (124, 3.5, 14x13)
        Canvas {
            id: closeBtn
            x: 124; y: 3.5; width: 14; height: 13
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.closeInk;
                ctx.lineWidth = 1.3; ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(2.5, 2.0); ctx.lineTo(11.5, 11.0);
                ctx.moveTo(11.5, 2.0); ctx.lineTo(2.5, 11.0);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { closeBtn.requestPaint(); } }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.dismissClicked() }
        }

        // Horizontal divider (38, 27.5, 99.5x1)
        Rectangle {
            x: 38; y: 27.5; width: 99.5; height: 1
            color: root.ruleColor
        }

        // Go to System Settings action link (38, 38, 99.5x14)
        Text {
            x: 38; y: 38; width: 99.5; height: 14
            text: root.actionText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.linkInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openSettingsClicked() }
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }
}
