import QtQuick
import QtQuick.Effects
import Ambrosia

// Enter User or Group Name sheet, pixel-matched to macOS 26 Finder's
// AFPUserGroupSheet.nib (313×97 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string promptText: "Enter a user or group name:"
    property string valueText: ""
    property var onAccept: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color disBtnFill: Theme.dark ? "#262626" : "#e2e2e2"
    readonly property color disBtnInk: Theme.dark ? "#6f6f6f" : "#9c9c9c"
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(prompt, cb) {
        promptText = prompt || "Enter a user or group name:";
        valueText = "";
        onAccept = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    function submit() {
        if (valueText.trim() === "")
            return;
        const cb = onAccept;
        const val = valueText.trim();
        dismiss();
        if (cb) cb(val);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 313
        height: 97
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 16×16 caution badge at (31, 33)
        Canvas {
            x: 31; y: 33; width: 16; height: 16
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.beginPath();
                c.moveTo(8, 1.5);
                c.lineTo(14.8, 13.8);
                c.lineTo(1.2, 13.8);
                c.closePath();
                c.fillStyle = "#ffcc00";
                c.fill();
                c.strokeStyle = "#ffffff";
                c.lineWidth = 1.1;
                c.stroke();
                c.fillStyle = "#ffffff";
                c.fillRect(7.3, 5.5, 1.4, 4.6);
                c.fillRect(7.3, 11.2, 1.4, 1.4);
            }
        }

        // Prompt label (x=54, y=15, w=244, h=14)
        Text {
            x: 54; y: 15; width: 244; height: 14
            text: sheet.promptText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Outer-rim small field (54-1=53, 34-1=33, 244+2=246, 22+2=24, radius=6)
        Rectangle {
            x: 53; y: 33; width: 246; height: 24; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: sheet.valueText; onTextChanged: sheet.valueText = text
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: TextInput.AlignVCenter; clip: true
                Keys.onReturnPressed: sheet.submit()
            }
        }

        // Small Cancel button (x=180, y=63, w=56, h=20, radius=5)
        Rectangle {
            x: 180; y: 63; width: 56; height: 20; radius: 5
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 11 }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Small OK button (x=246, y=63, w=52, h=20, radius=5)
        Rectangle {
            readonly property bool canOk: sheet.valueText.trim() !== ""
            x: 246; y: 63; width: 52; height: 20; radius: 5
            color: canOk ? (okA.pressed ? sheet.ctrlPressed : sheet.ctrlFill) : sheet.disBtnFill
            Text { anchors.centerIn: parent; text: "OK"; color: parent.canOk ? sheet.btnInk : sheet.disBtnInk; font.family: Theme.uiFont; font.pixelSize: 11 }
            MouseArea { id: okA; anchors.fill: parent; enabled: parent.canOk; onClicked: sheet.submit() }
        }
    }

    Keys.onEscapePressed: dismiss()
}
