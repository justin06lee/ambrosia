import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Mailbox ▸ New Mailbox…, pixel-matched to macOS 27.3 Mail's NewMailboxPanel.nib
// (418×216 pt sheet: 64×64 folder icon, "New Mailbox" heading + instructions,
// Location pop-up, Name text field, ? help button, Cancel / OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 418
    implicitHeight: 216
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string subtitleText: qsTr("Choose a location for the new mailbox, then enter a name for it.")
    property string location: "On My Computer"
    property var locations: ["On My Computer", "iCloud"]
    property bool locOpen: false
    property bool helpOpen: false
    signal created(string location, string name)

    readonly property bool canCreate: nameInput.text.trim().length > 0
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function open() {
        nameInput.text = "";
        locOpen = false;
        helpOpen = false;
        visible = true;
        nameInput.forceActiveFocus();
    }

    function dismiss() {
        locOpen = false;
        helpOpen = false;
        visible = false;
    }

    function submit() {
        const trimmed = nameInput.text.trim();
        if (trimmed === "") return;
        locOpen = false;
        helpOpen = false;
        visible = false;
        created(location, trimmed);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: sheet.matchNib ? undefined : parent
        y: 0
        width: 418
        height: 216
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: {
                sheet.locOpen = false;
                sheet.helpOpen = false;
            }
        }

        // 64×64 macOS 26 blue folder icon (x=20, y=20, art 22.5..81.5 × 28.5..75.5)
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20; width: 64; height: 64
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                // Back tab + folder body
                ctx.fillStyle = "#48b6f3";
                ctx.beginPath();
                ctx.moveTo(2.5, 13.5);
                ctx.quadraticCurveTo(2.5, 8.5, 7.5, 8.5);
                ctx.lineTo(21.5, 8.5);
                ctx.quadraticCurveTo(25.5, 8.5, 27.5, 12.5);
                ctx.lineTo(56.5, 12.5);
                ctx.quadraticCurveTo(61.5, 12.5, 61.5, 17.5);
                ctx.lineTo(61.5, 49.5);
                ctx.quadraticCurveTo(61.5, 55.5, 55.5, 55.5);
                ctx.lineTo(8.5, 55.5);
                ctx.quadraticCurveTo(2.5, 55.5, 2.5, 49.5);
                ctx.closePath();
                ctx.fill();

                // Front bright sky-blue face
                const grad = ctx.createLinearGradient(0, 16.5, 0, 55.5);
                grad.addColorStop(0.0, "#66cbfa");
                grad.addColorStop(1.0, "#41b2f0");
                ctx.fillStyle = grad;
                ctx.beginPath();
                ctx.roundedRect(2.5, 16.5, 59, 39, 5.5, 5.5);
                ctx.fill();

                // Subtle top highlight lip
                ctx.strokeStyle = "rgba(255,255,255,0.35)";
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.moveTo(7, 17);
                ctx.lineTo(57, 17);
                ctx.stroke();
            }
        }

        // Title: "New Mailbox" (x=92, y=20.5, 13 pt Bold)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 20.5
            width: 306
            horizontalAlignment: Text.AlignLeft
            text: qsTr("New Mailbox")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Instruction message (x=92, y=49.5, w=310, 11 pt Regular, 14 pt lineHeight)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 49.5; width: 310
            horizontalAlignment: Text.AlignLeft
            textFormat: Text.PlainText
            text: sheet.subtitleText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "Location:" label (right-aligned to x=84, y=110.5)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 110.5; width: 64
            horizontalAlignment: Text.AlignRight
            text: qsTr("Location:")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Location pop-up button (x=92, y=104, w=236, h=24, radius=7)
        Rectangle {
            id: locBtn
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 104; width: 236; height: 24; radius: 7
            color: locMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                width: parent.width - 30
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: sheet.location === "On My Computer" ? qsTr("On My Computer") : sheet.location
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 7.5
                y: 4.5
                width: 12; height: 15
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0);
                    ctx.lineTo(6.0, 2.8);
                    ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4);
                    ctx.lineTo(6.0, 12.6);
                    ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: locMa
                anchors.fill: parent
                onClicked: {
                    sheet.helpOpen = false;
                    sheet.locOpen = !sheet.locOpen;
                }
            }
        }

        // Location dropdown menu
        Rectangle {
            visible: sheet.locOpen
            z: 30
            anchors.left: locBtn.left
            y: 130; width: 236
            height: locCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: locCol
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: parent.right
                anchors.rightMargin: 4
                y: 4
                Repeater {
                    model: sheet.locations
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 18
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: modelData === "On My Computer" ? qsTr("On My Computer") : modelData
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: modelData === sheet.location
                            anchors.left: parent.left
                            anchors.leftMargin: 5
                            anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.location = modelData;
                                sheet.locOpen = false;
                            }
                        }
                    }
                }
            }
        }

        // "Name:" label (right-aligned to x=83.5, y=143.5)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 143.5; width: 63.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Name:")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Name text field (x=91, y=138, w=308, h=24, radius=6)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 91
            y: 138; width: 308; height: 24; radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.variableAxes: ({ opsz: 12 })
                renderType: TextInput.NativeRendering
                color: sheet.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            nameInput.forceActiveFocus();
                            mbNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: mbNameCtxMenu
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

        // Help ? circular button (x=20, y=172, w=24, h=24, radius=12)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 172; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "?"
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: helpMa
                anchors.fill: parent
                onClicked: {
                    sheet.locOpen = false;
                    sheet.helpOpen = !sheet.helpOpen;
                }
            }
        }

        // Inline help popover
        Rectangle {
            visible: sheet.helpOpen
            z: 30
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 124; width: 224; height: 42; radius: 8
            color: Theme.dark ? "#2c2c2c" : "#f9f9f9"
            border.width: 1
            border.color: Theme.dark ? "#4a4a4a" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 8
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Create a local mailbox on your computer or inside an IMAP account.")
                wrapMode: Text.WordWrap
                font.family: Theme.uiFont; font.pixelSize: 10
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
        }

        // Cancel button (x=254, y=172, w=66, h=24, radius=7)
        Rectangle {
            objectName: "cancelBtn"
            anchors.left: parent.left
            anchors.leftMargin: 254
            y: 172; width: 66; height: 24; radius: 7
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#017aff" : sheet.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.dismiss(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.dismiss(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=332, y=172, w=66, h=24, radius=7)
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left
            anchors.leftMargin: 332
            y: 172; width: 66; height: 24; radius: 7
            enabled: sheet.canCreate
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canCreate ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            border.width: activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
            border.color: activeFocus ? "#93b3f7" : sheet.fieldRim
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.submit(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.submit(); }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && sheet.canCreate) ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canCreate ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canCreate
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.locOpen || sheet.helpOpen
        target: card
        initialFocus: nameInput
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sheet.locOpen) sheet.locOpen = false;
        else if (sheet.helpOpen) sheet.helpOpen = false;
        else sheet.dismiss();
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: { if (sheet.locOpen) sheet.locOpen = false; else if (sheet.helpOpen) sheet.helpOpen = false; else sheet.dismiss(); }
    }

}
