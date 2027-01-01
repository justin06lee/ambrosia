import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Enter User or Group Name sheet, pixel-matched to macOS 27.3 Finder's
// AFPUserGroupSheet.nib (313×97 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property url iconSource: "qrc:/qt/qml/Files/art/folder.svg"
    property alias cardItem: card

    property string promptText: qsTr("Enter the name of the group you want to add:")
    property string valueText: ""
    onValueTextChanged: if (nameInput.text !== valueText) nameInput.text = valueText
    property bool isGroup: false
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color disBtnFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disBtnInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color radioOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color radioOnFill: activeControls ? "#007aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color radioDot: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(prompt, cb) {
        promptText = prompt || qsTr("Enter the name of the group you want to add:");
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

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
        clip: true

        // App / folder icon (18, 18, 26×26 pt) with 16×16 caution badge at (31, 33)
        Image {
            anchors.left: parent.left; anchors.leftMargin: 18; y: 18; width: 26; height: 26
            source: sheet.iconSource
            sourceSize: Qt.size(52, 52)
            smooth: true
        }
        Canvas {
            anchors.left: parent.left; anchors.leftMargin: 31; y: 33; width: 16; height: 16
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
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
            visible: !sheet.matchNib && sheet.promptText !== ""
            anchors.left: parent.left; anchors.leftMargin: 54; y: 15; width: 244; height: 14
            horizontalAlignment: Text.AlignLeft
            text: sheet.promptText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Outer-rim small field (54-1=53, 34-1=33, 244+2=246, 22+2=24, radius=6)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 53; y: 33; width: 246; height: 24; radius: 6
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: nameInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                horizontalAlignment: TextInput.AlignLeft
                text: sheet.valueText; onTextChanged: sheet.valueText = text
                color: sheet.labelInk; selectionColor: Theme.textHighlight; selectedTextColor: sheet.labelInk
                selectByMouse: true; font.family: Theme.uiFont; font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter; clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; ugNameMenu.open(); }
                }
                Platform.Menu {
                    id: ugNameMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: nameInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: nameInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: nameInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                }
            }
        }

        // Small User / Group radio pair (x=54 and x=105, y=66, 14×14)
        Item {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 54; y: 66; width: 46; height: 14
            Rectangle {
                anchors.left: parent.left
                width: 14; height: 14; radius: 7
                color: !sheet.isGroup ? sheet.radioOnFill : sheet.radioOffFill
                Rectangle {
                    visible: !sheet.isGroup
                    anchors.centerIn: parent; width: 5; height: 5; radius: 2.5
                    color: sheet.radioDot
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 18; y: 0; height: 14
                horizontalAlignment: Text.AlignLeft
                text: qsTr("User")
                color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.isGroup = false }
        }
        Item {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 105; y: 66; width: 56; height: 14
            Rectangle {
                anchors.left: parent.left
                width: 14; height: 14; radius: 7
                color: sheet.isGroup ? sheet.radioOnFill : sheet.radioOffFill
                Rectangle {
                    visible: sheet.isGroup
                    anchors.centerIn: parent; width: 5; height: 5; radius: 2.5
                    color: sheet.radioDot
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 18; y: 0; height: 14
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Group")
                color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.isGroup = true }
        }

        // Small Cancel button (x=180, y=63, w=56, h=20, radius=5)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 180; y: 63; width: 56; height: 20; radius: 5
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // Small OK button (x=246, y=63, w=52, h=20, radius=5)
        Rectangle {
            readonly property bool canOk: sheet.valueText.trim() !== ""
            anchors.left: parent.left; anchors.leftMargin: 246; y: 63; width: 52; height: 20; radius: 5
            color: canOk ? (okA.pressed ? sheet.ctrlPressed : sheet.ctrlFill) : sheet.disBtnFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: parent.canOk ? sheet.btnInk : sheet.disBtnInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
            MouseArea { id: okA; anchors.fill: parent; enabled: parent.canOk; onClicked: sheet.submit() }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
