import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Local Calendar Get Info sheet, pixel-matched to macOS 27.3 Calendar's
// LocalCalendarInspector.nib (526×224 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 526
    implicitHeight: 224

    property string headingText: matchNib ? "<<do not localize>>" : "Calendar"
    property string calendarName: ""
    property string calendarDescription: ""
    onCalendarDescriptionChanged: if (descEdit.text !== calendarDescription) descEdit.text = calendarDescription
    property color calendarColor: "#0a84ff"
    property var colorSwatches: ["#0a84ff", "#30d158", "#ff453a", "#ff9f0a", "#ff375f", "#bf5af2"]
    property bool ignoreAlerts: true
    property var onSave: null
    signal publishRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color checkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cal, cb) {
        headingText = (cal && cal.name) ? cal.name : "Calendar";
        calendarName = headingText;
        calendarDescription = (cal && cal.description) ? cal.description : "";
        calendarColor = (cal && cal.color) ? cal.color : "#0a84ff";
        ignoreAlerts = Boolean(cal && cal.ignoreAlerts);
        onSave = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onSave = null;
    }

    function submit() {
        const cb = onSave;
        const out = {
            name: calendarName.trim() || headingText,
            description: calendarDescription,
            color: calendarColor,
            ignoreAlerts: ignoreAlerts
        };
        dismiss();
        if (cb)
            cb(out);
    }

    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !colPop.menuOpen
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: localCalMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Undo"); enabled: Boolean(localCalMenu.targetField && localCalMenu.targetField.canUndo); onTriggered: localCalMenu.targetField.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: Boolean(localCalMenu.targetField && localCalMenu.targetField.canRedo); onTriggered: localCalMenu.targetField.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(localCalMenu.targetField && localCalMenu.targetField.selectedText.length > 0); onTriggered: localCalMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(localCalMenu.targetField && localCalMenu.targetField.selectedText.length > 0); onTriggered: localCalMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(localCalMenu.targetField && localCalMenu.targetField.canPaste); onTriggered: localCalMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(localCalMenu.targetField && localCalMenu.targetField.text.length > 0); onTriggered: localCalMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 526
        height: 224
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3b3b3b" : "#d0d0d0")
        clip: true

        // 64×64 icon slot (20, 20)
        Canvas {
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
                c.beginPath();
                c.roundedRect(3, 8, 22, 11, 3, 3);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 12, 58, 42, 4, 4);
                c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 17, 58, 39, 4, 4);
                c.fill();
            }
        }

        // Bold 14pt heading (99, 20, 360×17)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 99
            y: 20
            width: 360
            height: 17
            horizontalAlignment: Text.AlignLeft
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 14 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // "Name:" label (96.5, 51.5, 75.5×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 96.5
            y: 51.5
            width: 75.5
            height: 16
            text: qsTr("Name:")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Name outer-rim field (178.5, 46, 277.5×26, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 178.5
            y: 46
            width: 277.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 0
                height: parent.height
                horizontalAlignment: TextInput.AlignLeft
                text: sheet.calendarName
                onTextEdited: sheet.calendarName = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; localCalMenu.targetField = nameInput; localCalMenu.open(); }
                }
            }
        }

        // Color picker popup (465, 46, 41×24, r=7)
        PopupButton {
            id: colPop
            objectName: "calLocalColorPopup"
            anchors.left: parent.left
            anchors.leftMargin: 465
            y: 46
            width: 41
            height: 24
            radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            textInset: 8
            showSwatch: !sheet.matchNib
            accessibleLabel: qsTr("Calendar color")
            items: [
                { text: qsTr("Blue"), value: "#0a84ff", swatch: "#0a84ff" },
                { text: qsTr("Green"), value: "#30d158", swatch: "#30d158" },
                { text: qsTr("Red"), value: "#ff453a", swatch: "#ff453a" },
                { text: qsTr("Orange"), value: "#ff9f0a", swatch: "#ff9f0a" },
                { text: qsTr("Pink"), value: "#ff375f", swatch: "#ff375f" },
                { text: qsTr("Purple"), value: "#bf5af2", swatch: "#bf5af2" },
            ]
            current: String(sheet.calendarColor).toLowerCase()
            onChosen: (v) => sheet.calendarColor = String(v || "#0a84ff")
        }

        // "Description:" label (96.5, 83.5, 75.5×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 96.5
            y: 83.5
            width: 75.5
            height: 16
            text: qsTr("Description:")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Multiline Description outer-rim field (178.5, 80, 328.5×58, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 178.5
            y: 80
            width: 328.5
            height: 58
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim
            clip: true

            TextEdit {
                id: descEdit
                anchors.fill: parent
                anchors.margins: 5
                horizontalAlignment: TextEdit.AlignLeft
                text: sheet.calendarDescription
                onTextChanged: sheet.calendarDescription = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: TextEdit.NativeRendering
                wrapMode: TextEdit.Wrap
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; localCalMenu.targetField = descEdit; localCalMenu.open(); }
                }
            }
        }

        // "Ignore alerts" checkbox (179.5, 145, 16×16)
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 179.5
            y: 145
            width: 140
            height: 16

            Rectangle {
                anchors.left: parent.left
                width: 16
                height: 16
                radius: 4.5
                color: sheet.ignoreAlerts ? sheet.checkOnFill : sheet.checkOffFill

                Canvas {
                    anchors.fill: parent
                    visible: sheet.ignoreAlerts
                    property bool dark: sheet.dark
                    property bool act: sheet.activeControls
                    onDarkChanged: requestPaint()
                    onActChanged: requestPaint()
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = sheet.checkGlyph;
                        c.lineWidth = 1.7;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(4.0, 8.3);
                        c.lineTo(6.8, 11.2);
                        c.lineTo(12.0, 4.8);
                        c.stroke();
                    }
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 22
                y: 0.5
                height: 16
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Ignore alerts")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.ignoreAlerts = !sheet.ignoreAlerts
            }
        }

        // Publish… button (20, 180, 79×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 180
            width: 79
            height: 24
            radius: 7
            color: (pubArea.pressed && sheet.matchNib) ? sheet.ctrlPressed : sheet.ctrlFill
            opacity: sheet.matchNib ? 1.0 : 0.45

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "Publish..." : qsTr("Publish…")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: pubArea
                anchors.fill: parent
                enabled: sheet.matchNib
                onClicked: {
                    sheet.dismiss();
                    sheet.publishRequested();
                }
            }
        }

        // Cancel button (350, 180, 72×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 350
            y: 180
            width: 72
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (434, 180, 72×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 434
            y: 180
            width: 72
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: colPop.menuOpen
        initialFocus: nameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!colPop.menuOpen) dismiss(); }
}
