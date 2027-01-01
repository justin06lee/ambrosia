import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Subscribed Calendar Get Info sheet, pixel-matched to macOS 27.3 Calendar's
// SubscriptionCalendarInspector.nib (525×328 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 525
    implicitHeight: 328

    property string headingText: matchNib ? "<<do not localize>>" : "Subscribed Calendar"
    property string calendarName: ""
    property string colorName: ""
    property color swatchColor: "transparent"
    property var colorSwatches: [
        { name: "Blue", hex: "#1b89f5" },
        { name: "Green", hex: "#50b848" },
        { name: "Red", hex: "#ea4335" },
        { name: "Orange", hex: "#f59300" },
        { name: "Pink", hex: "#e64a8b" },
        { name: "Purple", hex: "#9b51e0" }
    ]
    property string subscriptionUrl: ""
    property string locationName: ""
    property var locationOptions: ["On My Computer", "iCloud"]
    property bool removeAlerts: true
    property bool removeAttachments: false
    property string lastUpdatedText: matchNib ? "<<do not localize>>" : qsTr("Never")
    property string autoRefresh: "Every 15 minutes"
    property var refreshOptions: ["No", "Every 5 minutes", "Every 15 minutes", "Every hour", "Every day", "Every week"]
    property bool ignoreAlerts: true
    property var onSave: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(info, cb) {
        headingText = (info && info.name) ? info.name : qsTr("Subscribed Calendar");
        calendarName = (info && info.name) ? info.name : "";
        subscriptionUrl = (info && info.url) ? info.url : "";
        locationName = (info && info.location && info.location !== "On My Mac") ? info.location : "On My Computer";
        removeAlerts = info ? (info.removeAlerts !== false) : true;
        removeAttachments = info ? !!info.removeAttachments : false;
        lastUpdatedText = (info && info.lastUpdated) ? info.lastUpdated : qsTr("Just now");
        autoRefresh = (info && info.autoRefresh) ? info.autoRefresh : "Every 15 minutes";
        ignoreAlerts = info ? (info.ignoreAlerts !== false) : true;
        swatchColor = (info && info.color) ? info.color : "#1b89f5";
        onSave = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onSave = null;
    }

    function submit() {
        const cb = onSave;
        const result = {
            name: calendarName.trim(),
            url: subscriptionUrl.trim(),
            location: locationName,
            removeAlerts: removeAlerts,
            removeAttachments: removeAttachments,
            autoRefresh: autoRefresh,
            ignoreAlerts: ignoreAlerts,
            color: swatchColor
        };
        visible = false;
        onSave = null;
        if (cb) cb(result);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !subColPop.menuOpen && !subLocPop.menuOpen && !subRefPop.menuOpen
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: subInfoMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Undo"); enabled: Boolean(subInfoMenu.targetField && subInfoMenu.targetField.canUndo); onTriggered: subInfoMenu.targetField.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: Boolean(subInfoMenu.targetField && subInfoMenu.targetField.canRedo); onTriggered: subInfoMenu.targetField.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(subInfoMenu.targetField && subInfoMenu.targetField.selectedText.length > 0); onTriggered: subInfoMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(subInfoMenu.targetField && subInfoMenu.targetField.selectedText.length > 0); onTriggered: subInfoMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(subInfoMenu.targetField && subInfoMenu.targetField.canPaste); onTriggered: subInfoMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(subInfoMenu.targetField && subInfoMenu.targetField.text.length > 0); onTriggered: subInfoMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 525
        height: 328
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
            shadowScale: 1
        }

        // Folder / calendar icon (20, 7, 64×64 pt).
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 7
            width: 64
            height: 64
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = "#56bcf7";
                ctx.beginPath();
                ctx.moveTo(4, 15);
                ctx.quadraticCurveTo(4, 10, 9, 10);
                ctx.lineTo(23, 10);
                ctx.quadraticCurveTo(26, 10, 29, 14);
                ctx.lineTo(55, 14);
                ctx.quadraticCurveTo(60, 14, 60, 19);
                ctx.lineTo(60, 52);
                ctx.quadraticCurveTo(60, 56, 55, 56);
                ctx.lineTo(9, 56);
                ctx.quadraticCurveTo(4, 56, 4, 52);
                ctx.closePath();
                ctx.fill();
                const g = ctx.createLinearGradient(0, 18, 0, 56);
                g.addColorStop(0, "#6ad0ff");
                g.addColorStop(1, "#3baae9");
                ctx.fillStyle = g;
                ctx.beginPath();
                ctx.roundedRect(4, 18, 56, 38, 4.5, 4.5);
                ctx.fill();
            }
        }

        // Heading (92, 7.5, 413×17 pt, 14pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 7.5
            width: 413
            height: 17
            horizontalAlignment: Text.AlignLeft
            text: sheet.headingText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 14 })
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Name: row (y = 33).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 90
            y: 38.5
            width: 122
            height: 16
            text: qsTr("Name:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 219
            y: 33
            width: 232
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: nameInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.calendarName
                onTextEdited: sheet.calendarName = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                KeyNavigation.tab: urlInput
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; subInfoMenu.targetField = nameInput; subInfoMenu.open(); }
                }
            }
        }

        // Color swatch popup (464, 34, 41×24 pt, radius 7).
        PopupButton {
            id: subColPop
            objectName: "calSubColorPopup"
            anchors.left: parent.left
            anchors.leftMargin: 464
            y: 34
            width: 41
            height: 24
            radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            textInset: 8
            showSwatch: sheet.swatchColor.a > 0
            accessibleLabel: qsTr("Subscription color")
            items: [
                { text: qsTr("Blue"), value: "#1b89f5", swatch: "#1b89f5" },
                { text: qsTr("Green"), value: "#50b848", swatch: "#50b848" },
                { text: qsTr("Red"), value: "#ea4335", swatch: "#ea4335" },
                { text: qsTr("Orange"), value: "#f59300", swatch: "#f59300" },
                { text: qsTr("Pink"), value: "#e64a8b", swatch: "#e64a8b" },
                { text: qsTr("Purple"), value: "#9b51e0", swatch: "#9b51e0" }
            ]
            current: sheet.swatchColor.toString().toLowerCase()
            onChosen: (v) => sheet.swatchColor = String(v || "#1b89f5")
        }

        // Subscribed to: row (y = 66).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 90
            y: 71.5
            width: 122
            height: 16
            text: qsTr("Subscribed to:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 219
            y: 66
            width: 287
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: urlInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: urlInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                text: sheet.subscriptionUrl
                onTextEdited: sheet.subscriptionUrl = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; subInfoMenu.targetField = urlInput; subInfoMenu.open(); }
                }
            }
        }

        // Location: row (y = 104).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 90
            y: 108.5
            width: 122
            height: 16
            text: qsTr("Location:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        PopupButton {
            id: subLocPop
            objectName: "calSubLocationPopup"
            anchors.left: parent.left
            anchors.leftMargin: 220
            y: 104
            width: 250
            height: 24
            radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Location")
            items: [
                { text: qsTr("On My Computer"), value: "On My Computer" },
                { text: qsTr("iCloud"), value: "iCloud" }
            ]
            current: sheet.locationName
            onChosen: (v) => sheet.locationName = String(v || sheet.locationName)
        }

        // Remove: Alerts & Attachments checkboxes (y = 140, y = 164).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 90
            y: 140.5
            width: 122
            height: 16
            text: qsTr("Remove:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: 220
            y: 140
            width: 110
            height: 16

            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 4.5
                color: sheet.removeAlerts ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    anchors.fill: parent
                    visible: sheet.removeAlerts
                    property color ink: sheet.checkTick
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath(); ctx.moveTo(3.8, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Alerts"); textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: sheet.checkLabelInk; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.removeAlerts = !sheet.removeAlerts }
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: 220
            y: 164
            width: 130
            height: 16

            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 4.5
                color: sheet.removeAttachments ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    anchors.fill: parent
                    visible: sheet.removeAttachments
                    property color ink: sheet.checkTick
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath(); ctx.moveTo(3.8, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Attachments"); textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: sheet.checkLabelInk; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.removeAttachments = !sheet.removeAttachments }
        }

        // Last updated: row (y = 192.5).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 90
            y: 192.5
            width: 122
            height: 16
            text: qsTr("Last updated:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 220
            y: 192.5
            width: 285
            height: 16
            horizontalAlignment: Text.AlignLeft
            text: sheet.lastUpdatedText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Auto-refresh: row (y = 222).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 90
            y: 226.5
            width: 122
            height: 16
            text: qsTr("Auto-refresh:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        PopupButton {
            id: subRefPop
            objectName: "calSubRefreshPopup"
            anchors.left: parent.left
            anchors.leftMargin: 220
            y: 222
            width: 250
            height: 24
            radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Auto-refresh")
            items: [
                { text: qsTr("No"), value: "No" },
                { text: qsTr("Every 5 minutes"), value: "Every 5 minutes" },
                { text: qsTr("Every 15 minutes"), value: "Every 15 minutes" },
                { text: qsTr("Every hour"), value: "Every hour" },
                { text: qsTr("Every day"), value: "Every day" },
                { text: qsTr("Every week"), value: "Every week" }
            ]
            current: sheet.autoRefresh
            onChosen: (v) => sheet.autoRefresh = String(v || sheet.autoRefresh)
        }

        // Ignore alerts checkbox (220, 260).
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 220
            y: 260
            width: 140
            height: 16

            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 4.5
                color: sheet.ignoreAlerts ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    anchors.fill: parent
                    visible: sheet.ignoreAlerts
                    property color ink: sheet.checkTick
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath(); ctx.moveTo(3.8, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Ignore alerts"); textFormat: Text.PlainText
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: sheet.checkLabelInk; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.ignoreAlerts = !sheet.ignoreAlerts }
        }

        // Cancel button (349, 284, 72×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 349
            y: 284
            width: 72
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelArea; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK primary button (433, 284, 72×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 433
            y: 284
            width: 72
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okArea; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        paused: subColPop.menuOpen || subLocPop.menuOpen || subRefPop.menuOpen
    }

    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!subColPop.menuOpen && !subLocPop.menuOpen && !subRefPop.menuOpen) sheet.submit(); }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!subColPop.menuOpen && !subLocPop.menuOpen && !subRefPop.menuOpen) sheet.dismiss(); }
}
