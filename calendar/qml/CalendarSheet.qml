import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// Calendar Get Info sheet, matched to macOS 27.3 Calendar's LocalCalendarInspector.nib
// (526×224 pt): 64 pt app icon, bold title, Name field + 41×24 color pop-up beside it,
// multi-line Description box, Ignore alerts checkbox, and Publish… / Cancel / OK buttons.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string headingOverride: ""
    // The calendar it is about.
    property string about: ""
    property string tint: Logic.blue
    property string descriptionText: ""
    property bool ignoreAlerts: true
    property bool colorMenuOpen: false
    signal publishRequested(string calendarId)

    implicitWidth: 526
    implicitHeight: 224
    width: implicitWidth
    height: implicitHeight

    function edit(id) {
        const calendar = window ? window.calendarOf(id) : null;
        if (calendar === null)
            return;
        about = id;
        tint = calendar.color;
        name.text = calendar.name;
        descriptionText = calendar.description ?? "";
        descEdit.text = descriptionText;
        ignoreAlerts = !!calendar.ignoreAlerts;
        colorMenuOpen = false;
        open();
    }
    function open() {
        visible = true;
        name.forceActiveFocus();
        name.selectAll();
    }
    function finish(keep) {
        if (!visible)
            return;
        visible = false;
        colorMenuOpen = false;
        const wanted = name.text.trim();
        if (keep && wanted !== "" && window)
            window.updateCalendar(about, wanted, tint, descriptionText, ignoreAlerts);
        if (window && window.takeKeys)
            window.takeKeys();
    }

    visible: false
    radius: window ? window.corner : 0
    color: matchNib ? "transparent" : Look.dim
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onWheel: (wheel) => wheel.accepted = true
        onPressed: sheet.colorMenuOpen = false
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 526
        height: 224
        radius: sheet.matchNib ? 0 : 16
        color: sheet.matchNib ? (sheet.dark ? "#242222" : "#ffffff") : Look.cardFill
        border.width: sheet.matchNib ? 0 : 1
        border.color: Look.formRim
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
            if (sheet.colorMenuOpen)
                sheet.colorMenuOpen = false;
            else
                sheet.finish(false);
        }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.finish(true); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.finish(true); }

        Image {
            id: calSheetIcon
            visible: !sheet.matchNib && status === Image.Ready
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            sourceSize: Qt.size(128, 128)
            source: sheet.matchNib ? "" : App.calendarIcon
        }
        Canvas {
            visible: sheet.matchNib || calSheetIcon.status !== Image.Ready
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 99
            y: 20.5
            width: 407
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.headingOverride !== "" ? sheet.headingOverride : (sheet.matchNib ? "<<do not localize>>" : qsTr("“%1” Info").arg((sheet.window ? sheet.window.calendarOf(sheet.about)?.name : null) ?? name.text))
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 14 })
            color: sheet.matchNib ? (sheet.dark ? "#fbfbfb" : "#050505") : Look.text
        }

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 96
            width: 75.5
            horizontalAlignment: Text.AlignRight
            y: 51.5
            text: qsTr("Name:")
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.matchNib ? (sheet.dark ? "#fbfbfb" : "#050505") : Look.text
        }

        Rectangle {
            id: nameBox
            anchors.left: parent.left
            anchors.leftMargin: 178.5
            y: 46
            width: 277.5
            height: 26
            radius: 7
            color: sheet.matchNib ? (sheet.dark ? "#171717" : "#ffffff") : Look.field
            border.width: 1
            border.color: name.activeFocus ? "transparent" : (sheet.matchNib ? (sheet.dark ? "#3f3e3e" : "#e0e0e0") : Look.fieldRim)
            Rectangle {
                visible: name.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: nameBox.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            TextInput {
                id: name
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.right: parent.right
                anchors.rightMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: TextInput.AlignLeft
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Name")
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            name.forceActiveFocus();
                            calNameCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: calNameCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: name.canUndo; onTriggered: name.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: name.canRedo; onTriggered: name.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: name.selectedText.length > 0; onTriggered: name.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: name.selectedText.length > 0; onTriggered: name.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: name.canPaste; onTriggered: name.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: name.text.length > 0; onTriggered: name.selectAll() }
                }
            }
        }

        // Color swatch pop-up button (x=465, y=46, 41×24, r=7)
        Rectangle {
            id: colorPop
            anchors.left: parent.left
            anchors.leftMargin: 465
            y: 46
            width: 41
            height: 24
            radius: 7
            color: colorMouse.pressed ? (sheet.dark ? "#4a4949" : "#dcdcdc") : (sheet.dark ? "#3b3a3a" : "#efefef")
            Accessible.role: Accessible.ComboBox
            Accessible.name: qsTr("Color")

            Rectangle {
                visible: !sheet.matchNib && sheet.tint !== ""
                anchors.left: parent.left
                anchors.leftMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                radius: 5
                color: sheet.tint
            }
            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 8
                y: 4.5
                width: 12
                height: 15
                property color ink: sheet.dark ? "#e5e5e5" : "#262626"
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }
            MouseArea {
                id: colorMouse
                anchors.fill: parent
                onClicked: sheet.colorMenuOpen = !sheet.colorMenuOpen
            }
        }

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 96
            width: 75.5
            horizontalAlignment: Text.AlignRight
            y: 83.5
            text: qsTr("Description:")
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.matchNib ? (sheet.dark ? "#fbfbfb" : "#050505") : Look.text
        }

        Rectangle {
            id: descBox
            anchors.left: parent.left
            anchors.leftMargin: 178.5
            y: 80
            width: 328.5
            height: 58
            radius: 7
            color: sheet.matchNib ? (sheet.dark ? "#171717" : "#ffffff") : Look.field
            border.width: 1
            border.color: descEdit.activeFocus ? "transparent" : (sheet.matchNib ? (sheet.dark ? "#3f3e3e" : "#e0e0e0") : Look.fieldRim)
            Rectangle {
                visible: descEdit.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: descBox.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            TextEdit {
                id: descEdit
                anchors { fill: parent; margins: 6 }
                horizontalAlignment: TextEdit.AlignLeft
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                onTextChanged: sheet.descriptionText = text
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            mouse.accepted = true;
                            descEdit.forceActiveFocus();
                            calDescCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: calDescCtxMenu
                    onAboutToShow: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen++
                    onAboutToHide: if (sheet.window && sheet.window.menusOpen !== undefined) sheet.window.menusOpen = Math.max(0, sheet.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: descEdit.canUndo; onTriggered: descEdit.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: descEdit.canRedo; onTriggered: descEdit.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: descEdit.selectedText.length > 0; onTriggered: descEdit.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: descEdit.selectedText.length > 0; onTriggered: descEdit.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: descEdit.canPaste; onTriggered: descEdit.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: descEdit.text.length > 0; onTriggered: descEdit.selectAll() }
                }
            }
        }

        // Ignore alerts checkbox (x=179.5, y=145.5)
        Item {
            id: ignoreRow
            anchors.left: parent.left
            anchors.leftMargin: 179.5
            y: 145.5
            width: 160
            height: 18
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: qsTr("Ignore alerts")
            Accessible.checked: sheet.ignoreAlerts
            Keys.onSpacePressed: (e) => { sheet.ignoreAlerts = !sheet.ignoreAlerts; e.accepted = true; }

            Rectangle {
                id: chkBox
                anchors.left: parent.left
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: sheet.ignoreAlerts
                    ? (sheet.activeControls ? "#017aff" : (sheet.dark ? "#4c4b4b" : "#e2e2e2"))
                    : (sheet.dark ? "#403f3f" : "#ebebeb")
                Canvas {
                    visible: sheet.ignoreAlerts
                    anchors.fill: parent
                    property color tick: sheet.activeControls ? "#ffffff" : (sheet.dark ? "#e3e2e2" : "#212121")
                    onTickChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tick;
                        ctx.lineWidth = 1.9;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 22
                y: 0
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Ignore alerts")
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.matchNib ? (sheet.dark ? "#e3e3e3" : "#343434") : Look.text
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sheet.ignoreAlerts = !sheet.ignoreAlerts
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 180
            width: 79
            height: 24
            radius: 7
            opacity: sheet.matchNib ? 1.0 : 0.45
            color: (pubMouse.pressed && sheet.matchNib) ? (sheet.dark ? "#4a4949" : "#dcdcdc") : (sheet.dark ? "#3b3a3a" : "#efefef")
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Look.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "Publish..." : qsTr("Publish…")
                color: sheet.dark ? "#e5e5e5" : "#262626"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: pubMouse
                anchors.fill: parent
                enabled: sheet.matchNib
                onClicked: sheet.publishRequested(sheet.about)
            }
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 350
            y: 180
            spacing: 12
            Rectangle {
                width: 72; height: 24; radius: 7
                color: cancelMouse.pressed ? (sheet.dark ? "#4a4949" : "#dcdcdc") : (sheet.dark ? "#3b3a3a" : "#efefef")
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: Look.fieldRim
                Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.dark ? "#e5e5e5" : "#262626"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
                MouseArea { id: cancelMouse; anchors.fill: parent; onClicked: sheet.finish(false) }
            }
            Rectangle {
                width: 72; height: 24; radius: 7
                color: !sheet.activeControls ? (sheet.dark ? "#3b3a3a" : "#efefef") : (okMouse.pressed ? "#0066d6" : "#017aff")
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: Look.fieldRim
                Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.activeControls ? "#ffffff" : (sheet.dark ? "#e5e5e5" : "#262626"); font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
                MouseArea { id: okMouse; anchors.fill: parent; onClicked: sheet.finish(true) }
            }
        }

        // Pop-up color picker dropdown anchored beneath colorPop
        Rectangle {
            visible: sheet.colorMenuOpen
            anchors.right: colorPop.right
            y: colorPop.y + colorPop.height + 4
            width: 136
            height: colorCol.implicitHeight + 10
            radius: 10
            color: Look.dark ? "#2c2c2c" : "#ffffff"
            border.width: 0.5
            border.color: Look.formRim
            z: 20

            Column {
                id: colorCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 5 }
                spacing: 1
                Repeater {
                    model: Logic.colors
                    Rectangle {
                        required property var modelData
                        readonly property bool chosen: modelData.value === sheet.tint
                        width: parent.width
                        height: 22
                        radius: 6
                        color: cmArea.containsMouse ? Theme.accent.bg : "transparent"
                        Row {
                            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                            spacing: 8
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 10; height: 10; radius: 5
                                color: modelData.value
                            }
                            Label {
                                text: modelData.name
                                font.pixelSize: 13
                                color: cmArea.containsMouse ? "#ffffff" : Look.text
                            }
                        }
                        MouseArea {
                            id: cmArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.tint = modelData.value;
                                sheet.colorMenuOpen = false;
                            }
                        }
                    }
                }
            }
        }
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: { if (sheet.colorMenuOpen) sheet.colorMenuOpen = false; else sheet.finish(false); }
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.colorMenuOpen
        target: card
    }
}
