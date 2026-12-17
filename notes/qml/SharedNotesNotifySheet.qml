import QtQuick
import QtQuick.Effects
import Ambrosia

// Shared Notes Notifications onboarding sheet, pixel-matched to macOS 26 Notes'
// ICMAllowNotificationsWindowController.nib (480×600 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property var onContinue: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color sepColor: Theme.dark ? "#393939" : "#d4d4d4"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#067eff" : "#0078f9")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: activeControls ? "#0064d2" : (Theme.dark ? "#464544" : "#cacaca")
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: activeControls ? "#ffffff" : (Theme.dark ? "#dfdfdf" : "#212121")

    function open(cb) {
        onContinue = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onContinue = null;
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
        width: 480
        height: 600
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 26pt centered headline (x=20, y=301, w=440, h=31)
        Text {
            x: 20
            y: 301
            width: 440
            height: 31
            text: "Keep Up with Your Shared Notes"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 26
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        // 13pt centered subtitle (x=20, y=354, w=440, h=16)
        Text {
            x: 20
            y: 354
            width: 440
            height: 16
            text: "Get notified when others make changes in your shared notes."
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        // 1pt horizontal separator (y=530.5)
        Rectangle {
            x: 0
            y: 530.5
            width: 480
            height: 1
            color: sheet.sepColor
        }

        // Tahoe pill "Continue" button (x=377.5, y=552, w=82.5, h=28, radius=14)
        Rectangle {
            x: 377.5
            y: 552
            width: 82.5
            height: 28
            radius: 14
            color: contArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Continue"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: contArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onContinue;
                    sheet.dismiss();
                    if (cb) cb();
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
