import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 CoreBluetoothUI.framework CBPairViewController.nib (515x232).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool hostedInSheet: false
    property string headingText: matchNib ? "Pairing Request Text" : qsTr("Pairing Request")
    property string explanationText: matchNib ? "Pairing Request Explanation" : ""
    property string passkeyText: "000000"
    property int enteredDigits: -1

    signal cancelClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelClicked()
    }

    implicitWidth: 515
    implicitHeight: 232

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color pinInk: dark ? "#828181" : "#8c8c8c"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Original Ambrosia 64x64 Bluetooth squircle icon (20, 20)
    Canvas {
        id: btIcon
        anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var g = ctx.createLinearGradient(0, 6, 0, 58);
            g.addColorStop(0.0, "#19a7ff");
            g.addColorStop(1.0, "#006eff");
            ctx.fillStyle = g;
            ctx.beginPath();
            ctx.roundedRect(6, 6, 52, 52, 13, 13);
            ctx.fill();
            // Bluetooth rune
            ctx.strokeStyle = "#ffffff";
            ctx.lineWidth = 3.2;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(22.5, 22.5);
            ctx.lineTo(41.5, 40.5);
            ctx.lineTo(31.5, 49.5);
            ctx.lineTo(31.5, 14.5);
            ctx.lineTo(41.5, 23.5);
            ctx.lineTo(22.5, 41.5);
            ctx.stroke();
        }
        Connections { target: root; function onDarkChanged() { btIcon.requestPaint(); } }
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 92; y: 20; width: 403; height: 17
        text: root.headingText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 92; y: 45; width: 403; height: 28
        text: root.explanationText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.ink
        wrapMode: Text.WordWrap
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 185; y: 97; width: 175; height: 52
        text: root.passkeyText
        font.family: Theme.uiFont; font.pixelSize: 44
        color: root.pinInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        visible: root.enteredDigits >= 0
        anchors.left: parent.left; anchors.leftMargin: 92; y: 154; width: 403; height: 18
        text: qsTr("Entered %1 of %2 digits").arg(Math.max(0, root.enteredDigits)).arg(root.passkeyText.length)
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.pinInk
        horizontalAlignment: Text.AlignHCenter
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 424; y: 188; width: 71; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: qsTr("Cancel"); font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; objectName: "btDisplayPasskeyCancelBtn"; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
}
