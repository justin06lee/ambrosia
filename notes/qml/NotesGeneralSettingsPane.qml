import QtQuick
import Ambrosia

// Notes Settings General pane, pixel-matched to macOS 26 Notes'
// Settings.storyboardc SettingsGeneral (548×751 pt).
Rectangle {
    id: root

    implicitWidth: 548
    implicitHeight: 751
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string sortBy: "Date Edited"
    property string newNotesStartWith: "Title"
    property string defaultAccount: "iCloud"
    property bool groupByDate: true
    property bool resumeQuickNote: true
    property bool sortCheckedItems: true
    property bool allowMentionNotifications: true
    property bool enableOnMyMac: true
    property int textSizeStep: 3 // 0..6
    property bool darkNoteBackgrounds: true
    property string lockedAccount: "iCloud"
    property string lockMethod: ""
    property bool useTouchId: true
    property string touchIdNote: "Do not localize"

    signal setPasswordClicked()
    signal resetPasswordClicked()
    signal enterPasswordClicked()
    signal helpClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color checkInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color helperInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color trackGray: Theme.dark ? "#343434" : "#dedede"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"

    component SettingPopup: Rectangle {
        property string label: ""
        signal clicked()
        x: 157; width: 371; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 10; width: parent.width - 30; height: parent.height
            text: parent.label
            visible: parent.label.length > 0
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.btnInk;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.2);
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.8);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component SettingCheck: Item {
        property bool checked: true
        property string label: ""
        signal clicked()
        height: 16; width: 320

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 5
            color: parent.checked ? root.accentBlue : root.trackGray

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = "#ffffff";
                    ctx.lineWidth = 2.0;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22.5; y: 0; height: 16
            text: parent.label
            color: root.checkInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Section 1: Sort / Start With / Default Account
    Text { x: 18; y: 19; width: 131; height: 16; text: "Sort notes by:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 15; label: root.sortBy }

    Text { x: 18; y: 50; width: 131; height: 16; text: "New notes start with:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 46; label: root.newNotesStartWith }

    Text { x: 18; y: 81; width: 131; height: 16; text: "Default account:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 77; label: root.defaultAccount }

    Text { x: 163; y: 109; width: 365; height: 14; text: "Siri uses this default account when creating notes."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    SettingCheck { x: 157; y: 138; checked: root.groupByDate; label: "Group notes by date"; onClicked: root.groupByDate = !root.groupByDate }
    Text { x: 177; y: 158; width: 352; height: 14; text: "When sorted by Date Edited or Date Created, group notes by date."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    SettingCheck { x: 157; y: 192; checked: root.resumeQuickNote; label: "Always resume to last Quick Note"; onClicked: root.resumeQuickNote = !root.resumeQuickNote }
    Text { x: 177; y: 212; width: 352; height: 28; text: "When invoking Quick Note using a hot corner or keyboard shortcut, resume to last Quick Note instead of creating a new one."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    SettingCheck { x: 157; y: 260; checked: root.sortCheckedItems; label: "Automatically sort checked items"; onClicked: root.sortCheckedItems = !root.sortCheckedItems }
    Text { x: 177; y: 280; width: 352; height: 28; text: "Automatically move checklist items to the bottom of the list as they are checked."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    SettingCheck { x: 157; y: 328; checked: root.allowMentionNotifications; label: "Allow mention notifications"; onClicked: root.allowMentionNotifications = !root.allowMentionNotifications }
    Text { x: 177; y: 348; width: 352; height: 28; text: "Receive notifications on this Mac when your name is mentioned in shared notes."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    SettingCheck { x: 158; y: 396; checked: root.enableOnMyMac; label: "Enable the On My Mac account"; onClicked: root.enableOnMyMac = !root.enableOnMyMac }
    Text { x: 178; y: 416; width: 352; height: 28; text: "Notes in On My Mac are stored on this computer. Disabling this account doesn’t affect your other notes."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    // Divider 1 (y=459.5)
    Rectangle { x: 20; y: 459.5; width: 508; height: 1; color: root.sepColor }

    // Section 2: Default text size slider + dark backgrounds
    Text { x: 18; y: 490; width: 131; height: 16; text: "Default text size:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Text { x: 158; y: 478; text: "A"; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 9 }
    Text { x: 518; y: 476; text: "A"; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 13 }

    // 7-tick macOS 26 slider (x=157, y=498, w=371, track h=6, knob 20×16 r=8)
    Item {
        x: 157; y: 493; width: 371; height: 20

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.trackGray
            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.round((root.textSizeStep / 6.0) * (parent.width - 20)) + 10)
                height: 6; radius: 3
                color: root.accentBlue
            }
        }

        // 7 subtle tick dots beneath track
        Repeater {
            model: 7
            delegate: Rectangle {
                required property int index
                x: Math.round(10 + (index / 6.0) * 351) - 1
                y: 14; width: 2; height: 2; radius: 1
                color: Theme.dark ? "#555555" : "#bcbcbc"
            }
        }

        // White pill thumb (20×16, r=8)
        Rectangle {
            x: Math.round((root.textSizeStep / 6.0) * (parent.width - 20))
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: Theme.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                root.textSizeStep = Math.max(0, Math.min(6, Math.round((m.x - 10) / 351.0 * 6)));
            }
        }
    }

    SettingCheck { x: 158; y: 521; checked: root.darkNoteBackgrounds; label: "Use dark backgrounds for note content"; onClicked: root.darkNoteBackgrounds = !root.darkNoteBackgrounds }

    // Divider 2 (y=552.5)
    Rectangle { x: 20; y: 552.5; width: 508; height: 1; color: root.sepColor }

    // Section 3: Locked notes
    Text { x: 18; y: 575; width: 131; height: 16; text: "Locked notes:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 571; label: root.lockedAccount }
    SettingPopup { y: 603; label: root.lockMethod }

    Rectangle {
        x: 157; y: 635; width: 130.5; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Set Password…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setPasswordClicked() }
    }

    Rectangle {
        x: 299.5; y: 635; width: 130.5; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Reset Password…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetPasswordClicked() }
    }

    SettingCheck { x: 158; y: 671; checked: root.useTouchId; label: "Use Touch ID"; onClicked: root.useTouchId = !root.useTouchId }
    Text { x: 178; y: 691; width: 220; height: 14; text: root.touchIdNote; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 178; y: 714; width: 110; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Enter Password…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.enterPasswordClicked() }
    }

    // Help (?) circle button (x=504, y=713, 24×24, r=12)
    Rectangle {
        x: 504; y: 713; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
