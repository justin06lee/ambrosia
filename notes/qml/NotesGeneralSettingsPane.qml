import QtQuick
import Ambrosia

// Notes Settings General pane, pixel-matched to macOS 27.3 Notes'
// Settings.storyboardc SettingsGeneral (548×751 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    implicitWidth: 548
    implicitHeight: 745
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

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

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color helperInk: dark ? "#dadada" : "#515151"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color accentBlue: Theme.accentName === "blue" ? (dark ? "#0d7eff" : "#0078fb") : Theme.accent.bg
    readonly property color checkOnFill: activeControls ? accentBlue : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color sliderFill: activeControls ? "#0d7eff" : (dark ? "#565454" : "#c5c5c5")
    readonly property color trackGray: dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    component SettingPopup: Rectangle {
        property string label: ""
        signal clicked()
        x: 157; width: 371; height: 24; radius: 7
        color: root.btnFill

        Text {
            x: 12; width: parent.width - 30; height: parent.height
            text: parent.label
            visible: parent.label.length > 0
            color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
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
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.trackGray

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.checkOnTick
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
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22.5; y: 0.5; height: 16
            text: parent.label
            color: root.checkInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    Item {
        x: 0; y: 0; width: root.width; height: 745

    // Section 1: Sort / Start With / Default Account
    Text { x: 18; y: 13.5; width: 131; height: 16; text: "Sort notes by:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 9; label: root.sortBy }

    Text { x: 18; y: 44.5; width: 131; height: 16; text: "New notes start with:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 40; label: root.newNotesStartWith }

    Text { x: 18; y: 75.5; width: 131; height: 16; text: "Default account:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 71; label: root.defaultAccount }

    Text { x: 163; y: 103; width: 365; height: 14; text: "Siri uses this default account when creating notes."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }

    SettingCheck { x: 157; y: 132; checked: root.groupByDate; label: "Group notes by date"; onClicked: root.groupByDate = !root.groupByDate }
    Text { x: 177; y: 152; width: 365; height: 14; text: "When sorted by Date Edited or Date Created, group notes by date."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }

    SettingCheck { x: 157; y: 186; checked: root.resumeQuickNote; label: "Always resume to last Quick Note"; onClicked: root.resumeQuickNote = !root.resumeQuickNote }
    Text { x: 177; y: 206.5; width: 349; height: 28; text: "When invoking Quick Note using a hot corner or keyboard shortcut, resume to last Quick Note instead of creating a new one."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    SettingCheck { x: 157; y: 254; checked: root.sortCheckedItems; label: "Automatically sort checked items"; onClicked: root.sortCheckedItems = !root.sortCheckedItems }
    Text { x: 177; y: 274.5; width: 336; height: 28; text: "Automatically move checklist items to the bottom of the list as they are checked."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    SettingCheck { x: 157; y: 322; checked: root.allowMentionNotifications; label: "Allow mention notifications"; onClicked: root.allowMentionNotifications = !root.allowMentionNotifications }
    Text { x: 177; y: 342.5; width: 350; height: 28; text: "Receive notifications on this Mac when your name is mentioned in shared notes."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    SettingCheck { x: 158; y: 390; checked: root.enableOnMyMac; label: "Enable the On My Mac account"; onClicked: root.enableOnMyMac = !root.enableOnMyMac }
    Text { x: 178; y: 410.5; width: 350; height: 28; text: "Notes in On My Mac are stored on this computer. Disabling this account doesn’t affect your other notes."; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; wrapMode: Text.WordWrap; lineHeightMode: Text.FixedHeight; lineHeight: 14 }

    // Divider 1 (y=453.5)
    Rectangle { x: 20; y: 453.5; width: 508; height: 1; color: root.sepColor }

    // Section 2: Default text size slider + dark backgrounds
    Text { x: 18; y: 484.5; width: 131; height: 16; text: "Default text size:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Text { x: 158; y: 471.5; text: "A"; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.Normal; font.variableAxes: ({ opsz: 9 }); renderType: Text.NativeRendering }
    Text { x: 518; y: 469.5; text: "A"; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // 7-tick macOS 27.3 slider (x=157, y=487, w=371, track h=6, knob 20×16 r=8)
    Item {
        x: 157; y: 487; width: 371; height: 20

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.trackGray
            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.round((root.textSizeStep / 6.0) * (parent.width - 20)) + 10)
                height: 6; radius: 3
                color: root.sliderFill
            }
        }

        // 7 subtle tick dots beneath track
        Repeater {
            model: 7
            delegate: Rectangle {
                required property int index
                x: Math.round(10 + (index / 6.0) * 351) - 1
                y: 14; width: 2; height: 2; radius: 1
                color: root.dark ? "#5a5959" : "#e4e4e4"
            }
        }

        // White pill thumb (20×16, r=8)
        Rectangle {
            x: Math.round((root.textSizeStep / 6.0) * (parent.width - 20))
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                root.textSizeStep = Math.max(0, Math.min(6, Math.round((m.x - 10) / 351.0 * 6)));
            }
        }
    }

    SettingCheck { x: 158; y: 515; checked: root.darkNoteBackgrounds; label: "Use dark backgrounds for note content"; onClicked: root.darkNoteBackgrounds = !root.darkNoteBackgrounds }

    // Divider 2 (y=546.5)
    Rectangle { x: 20; y: 546.5; width: 508; height: 1; color: root.sepColor }

    // Section 3: Locked notes
    Text { x: 18; y: 569.5; width: 131; height: 16; text: "Locked notes:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SettingPopup { y: 565; label: root.lockedAccount }
    SettingPopup { y: 597; label: root.lockMethod }

    Rectangle {
        x: 157; y: 629; width: 130.5; height: 24; radius: 7
        color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.matchNib ? "Set Password..." : "Set Password…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setPasswordClicked() }
    }

    Rectangle {
        x: 299.5; y: 629; width: 130.5; height: 24; radius: 7
        color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.matchNib ? "Reset Password..." : "Reset Password…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.resetPasswordClicked() }
    }

    SettingCheck { x: 158; y: 665; checked: root.useTouchId; label: "Use Touch ID"; onClicked: root.useTouchId = !root.useTouchId }
    Text { x: 178; y: 685; width: 220; height: 14; text: root.touchIdNote; color: root.helperInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 178; y: 708; width: 110; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.matchNib ? "Enter Password..." : "Enter Password…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.enterPasswordClicked() }
    }

    // Help (?) circle button (x=504, y=707, 24×24, r=12)
    Rectangle {
        x: 504; y: 707; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "?"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    }
}
