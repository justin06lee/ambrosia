import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Mail

// Mailbox ▸ Out of Office…, pixel-matched to macOS 27.3 Mail's
// OofPanel.nib (562×449 pt sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 562
    implicitHeight: 449
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showEditors: true
    property bool showSpinner: false
    property alias cardItem: card

    property bool oofEnabled: true
    property string scheduleMode: "Until disabled" // "Until disabled" | "While scheduled"
    property string startText: "2/13/1982,     1:00 AM"
    onStartTextChanged: if (startInput.text !== startText) startInput.text = startText
    property string endText: "2/13/1982,     1:00 AM"
    onEndTextChanged: if (endInput.text !== endText) endInput.text = endText
    property bool menuOpen: false

    readonly property var modeChoices: ["Until disabled", "While scheduled"]

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color dpFill: dark ? "#171717" : "#ffffff"
    readonly property color dpRim: dark ? "#323131" : "#efefef"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color stepperDiv: dark ? "#514f4f" : "#cbcbcb"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"

    property date startDate: new Date()
    property date endDate: new Date(Date.now() + 7 * 86400000)

    function formatOofDate(d) {
        const loc = Qt.locale();
        const name = String(loc.name || "").toLowerCase();
        const h24 = (typeof App !== "undefined" && App && App.hour24);
        const dt = new Date(d.getFullYear(), d.getMonth(), d.getDate(), 9, 0, 0);
        if (name.startsWith("ko")) {
            const datePart = dt.getFullYear() + ". " + (dt.getMonth() + 1) + ". " + dt.getDate() + ".";
            return datePart + " " + (h24 ? "09:00" : "오전 9:00");
        }
        if (name.startsWith("ar")) {
            const datePart = loc.toString(dt, "d/M/yyyy");
            const timePart = h24 ? loc.toString(dt, "HH:mm") : loc.toString(dt, "h:mm AP");
            return datePart + "، " + timePart;
        }
        const timePart = h24 ? "09:00" : "9:00 AM";
        return (dt.getMonth() + 1) + "/" + dt.getDate() + "/" + dt.getFullYear() + ",   " + timePart;
    }
    function stepOofDate(which, deltaDays) {
        if (which === "start") {
            startDate = new Date(startDate.getTime() + deltaDays * 86400000);
            startText = formatOofDate(startDate);
            if (endDate.getTime() < startDate.getTime()) {
                endDate = new Date(startDate.getTime());
                endText = formatOofDate(endDate);
            }
        } else {
            const candidate = new Date(endDate.getTime() + deltaDays * 86400000);
            endDate = candidate.getTime() < startDate.getTime() ? new Date(startDate.getTime()) : candidate;
            endText = formatOofDate(endDate);
        }
    }

    function open() {
        startDate = new Date();
        endDate = new Date(startDate.getTime() + 7 * 86400000);
        startText = formatOofDate(startDate);
        endText = formatOofDate(endDate);
        oofEnabled = Prefs.oofEnabled;
        scheduleMode = Prefs.oofScheduleMode || "Until disabled";
        internalEdit.text = Prefs.oofInternalReply || "";
        externalEdit.text = Prefs.oofExternalReply || "";
        menuOpen = false;
        showSpinner = false;
        visible = true;
    }

    function dismiss() {
        Prefs.oofEnabled = oofEnabled;
        Prefs.oofScheduleMode = scheduleMode;
        Prefs.oofInternalReply = internalEdit.text;
        Prefs.oofExternalReply = externalEdit.text;
        menuOpen = false;
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.menuOpen) sheet.menuOpen = false;
            else sheet.dismiss();
        }
    }
    Platform.Menu {
        id: oofEditMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Undo"); enabled: Boolean(oofEditMenu.targetField && oofEditMenu.targetField.canUndo); onTriggered: oofEditMenu.targetField.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: Boolean(oofEditMenu.targetField && oofEditMenu.targetField.canRedo); onTriggered: oofEditMenu.targetField.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(oofEditMenu.targetField && oofEditMenu.targetField.selectedText.length > 0); onTriggered: oofEditMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(oofEditMenu.targetField && oofEditMenu.targetField.selectedText.length > 0); onTriggered: oofEditMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(oofEditMenu.targetField && oofEditMenu.targetField.canPaste); onTriggered: oofEditMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(oofEditMenu.targetField && oofEditMenu.targetField.text.length > 0); onTriggered: oofEditMenu.targetField.selectAll() }
    }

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

    component DateStepper: Rectangle {
        id: st
        signal stepUp()
        signal stepDown()
        width: 17; height: 20; radius: 5.5
        color: sheet.ctrlFill

        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 1; anchors.rightMargin: 1
            y: 9.5; height: 1
            color: sheet.stepperDiv
        }

        Canvas {
            anchors.fill: parent
            property color ink: sheet.labelInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.3;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(5.7, 7.6); ctx.lineTo(8.5, 4.7); ctx.lineTo(11.3, 7.6);
                ctx.moveTo(5.7, 12.4); ctx.lineTo(8.5, 15.3); ctx.lineTo(11.3, 12.4);
                ctx.stroke();
            }
        }
        MouseArea {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.top: parent.top; height: parent.height / 2
            onClicked: st.stepUp()
        }
        MouseArea {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.bottom: parent.bottom; height: parent.height / 2
            onClicked: st.stepDown()
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: sheet.matchNib ? undefined : parent
        y: 0
        width: 562
        height: 449
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3a3a3a" : "#e0e0e0")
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
            onPressed: sheet.menuOpen = false
        }

        // Row 1: Send Out of Office replies checkbox + schedule popup + spinner
        Item {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 24; width: 185; height: 16
            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.oofEnabled ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    visible: sheet.oofEnabled
                    anchors.fill: parent
                    property color tickColor: sheet.checkTick
                    onTickColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tickColor;
                        ctx.lineWidth = 1.8;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.2, 8.2);
                        ctx.lineTo(6.9, 11.0);
                        ctx.lineTo(11.9, 5.2);
                        ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: qsTr("Send Out of Office replies:")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.checkInk
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.oofEnabled = !sheet.oofEnabled }
        }

        Rectangle {
            id: modePop
            anchors.left: parent.left; anchors.leftMargin: 211; y: 20; width: 148; height: 24; radius: 7
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: sheet.scheduleMode
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }
            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 7.5
                y: 4.5; width: 12; height: 15
                property color chevInk: sheet.labelInk
                onChevInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = chevInk;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }
            MouseArea { id: popMa; anchors.fill: parent; onClicked: sheet.menuOpen = !sheet.menuOpen }
        }

        // 8-spoke macOS progress spinner (x=367, y=24, 16×16)
        Canvas {
            visible: sheet.showSpinner
            anchors.left: parent.left; anchors.leftMargin: 367; y: 24; width: 16; height: 16
            property bool darkMode: sheet.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.lineCap = "round";
                ctx.lineWidth = 1.5;
                for (let i = 0; i < 8; i++) {
                    const ang = (i * Math.PI) / 4 - Math.PI / 2;
                    const alpha = 0.25 + 0.55 * (i / 7);
                    ctx.strokeStyle = darkMode
                        ? "rgba(180,180,180," + alpha.toFixed(2) + ")"
                        : "rgba(110,110,110," + alpha.toFixed(2) + ")";
                    ctx.beginPath();
                    ctx.moveTo(8 + Math.cos(ang) * 3.6, 8 + Math.sin(ang) * 3.6);
                    ctx.lineTo(8 + Math.cos(ang) * 6.8, 8 + Math.sin(ang) * 6.8);
                    ctx.stroke();
                }
            }
        }

        // Row 2: Starting + DatePicker + Stepper, Ending + DatePicker + Stepper
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 49; height: 22
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Starting")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 69; y: 49; width: 126.5; height: 22; radius: 5.5
            color: sheet.dpFill
            border.width: 1
            border.color: startInput.activeFocus ? "#017aff" : sheet.dpRim
            Rectangle {
                visible: sheet.dark && !startInput.activeFocus
                anchors.fill: parent; anchors.margins: 1; radius: 4.5
                color: "transparent"; border.width: 2; border.color: "#191919"
            }
            TextInput {
                id: startInput
                anchors.fill: parent; anchors.leftMargin: 11.5; anchors.rightMargin: 4
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: sheet.startText
                onTextChanged: sheet.startText = text
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                color: sheet.headingInk
                renderType: Text.NativeRendering
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onUpPressed: sheet.stepOofDate("start", 1)
                Keys.onDownPressed: sheet.stepOofDate("start", -1)
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; oofEditMenu.targetField = startInput; oofEditMenu.open(); }
                }
            }
        }
        DateStepper { anchors.left: parent.left; anchors.leftMargin: 198.5; y: 50; onStepUp: sheet.stepOofDate("start", 1); onStepDown: sheet.stepOofDate("start", -1) }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 236; y: 49; height: 22
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Ending")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 278.5; y: 49; width: 126.5; height: 22; radius: 5.5
            color: sheet.dpFill
            border.width: 1
            border.color: endInput.activeFocus ? "#017aff" : sheet.dpRim
            Rectangle {
                visible: sheet.dark && !endInput.activeFocus
                anchors.fill: parent; anchors.margins: 1; radius: 4.5
                color: "transparent"; border.width: 2; border.color: "#191919"
            }
            TextInput {
                id: endInput
                anchors.fill: parent; anchors.leftMargin: 11.5; anchors.rightMargin: 4
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: sheet.endText
                onTextChanged: sheet.endText = text
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                color: sheet.headingInk
                renderType: Text.NativeRendering
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onUpPressed: sheet.stepOofDate("end", 1)
                Keys.onDownPressed: sheet.stepOofDate("end", -1)
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; oofEditMenu.targetField = endInput; oofEditMenu.open(); }
                }
            }
        }
        DateStepper { anchors.left: parent.left; anchors.leftMargin: 408; y: 50; onStepUp: sheet.stepOofDate("end", 1); onStepDown: sheet.stepOofDate("end", -1) }

        // Internal Reply section
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 78.5; width: 140
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Internal Reply:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            visible: sheet.showEditors
            anchors.left: parent.left; anchors.leftMargin: 20; y: 99; width: 522; height: 149; radius: 6
            color: sheet.dpFill
            border.width: 1
            border.color: internalEdit.activeFocus ? "#017aff" : sheet.boxBorder
            Flickable {
                anchors.fill: parent; anchors.margins: 6
                contentWidth: width; contentHeight: Math.max(height, internalEdit.paintedHeight)
                clip: true
                TextEdit {
                    id: internalEdit
                    width: parent.width; wrapMode: TextEdit.Wrap
                    horizontalAlignment: TextEdit.AlignLeft
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: sheet.headingInk
                    selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                    selectByMouse: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; oofEditMenu.targetField = internalEdit; oofEditMenu.open(); }
                    }
                }
            }
        }

        // External Reply section
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 258; width: 140
            horizontalAlignment: Text.AlignLeft
            text: qsTr("External Reply:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            visible: sheet.showEditors
            anchors.left: parent.left; anchors.leftMargin: 20; y: 280; width: 522; height: 149; radius: 6
            color: sheet.dpFill
            border.width: 1
            border.color: externalEdit.activeFocus ? "#017aff" : sheet.boxBorder
            Flickable {
                anchors.fill: parent; anchors.margins: 6
                contentWidth: width; contentHeight: Math.max(height, externalEdit.paintedHeight)
                clip: true
                TextEdit {
                    id: externalEdit
                    width: parent.width; wrapMode: TextEdit.Wrap
                    horizontalAlignment: TextEdit.AlignLeft
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: sheet.headingInk
                    selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                    selectByMouse: true
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; oofEditMenu.targetField = externalEdit; oofEditMenu.open(); }
                    }
                }
            }
        }

        // Dropdown menu for schedule mode
        Rectangle {
            visible: sheet.menuOpen
            anchors.left: modePop.left; y: modePop.y + modePop.height + 4
            width: modePop.width
            height: modeCol.implicitHeight + 8
            radius: 8; z: 20
            color: sheet.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: sheet.dark ? "#444444" : "#d8d8d8"
            Column {
                id: modeCol
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: parent.top; anchors.margins: 4
                Repeater {
                    model: sheet.modeChoices
                    delegate: Rectangle {
                        required property string modelData
                        width: modeCol.width; height: 22; radius: 4
                        color: mMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                            text: modelData === sheet.scheduleMode ? "✓" : ""
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: mMa.containsMouse ? "#ffffff" : sheet.labelInk
                        }
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 24; anchors.right: parent.right; anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            text: modelData
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: mMa.containsMouse ? "#ffffff" : sheet.labelInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: mMa; anchors.fill: parent; hoverEnabled: true
                            onClicked: { sheet.scheduleMode = modelData; sheet.menuOpen = false; }
                        }
                    }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.menuOpen
        target: card
    }
}
