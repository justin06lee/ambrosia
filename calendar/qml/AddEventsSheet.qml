import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar iTIP "Adding new events" destination picker sheet, pixel-matched to
// macOS 27.3 Calendar's iTIPelements.nib (347×192 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 347
    implicitHeight: 192

    property string titleText: qsTr("Adding new events")
    property string messageText: qsTr("This calendar contains new events. Please select a destination calendar:")
    // Each entry may be a string or an object { id, label } so callers resolve by
    // stable id/index even when two calendars share a name or one is named "New Calendar".
    property var calendars: matchNib ? ["Item1", "Item2", "Item3"] : []
    property int selectedIndex: 0
    property bool menuOpen: false
    property int menuIndex: 0
    property var onAccept: null
    property var onCancel: null

    function labelOf(item) {
        if (item === null || item === undefined) return "";
        if (typeof item === "string") return item;
        if (item.label !== undefined) return String(item.label);
        if (item.name !== undefined) return String(item.name);
        return String(item);
    }

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(calendarList, cb, cancelCb, customMessage) {
        if (calendarList && calendarList.length > 0)
            calendars = calendarList;
        if (customMessage !== undefined && customMessage !== null && String(customMessage).length > 0)
            messageText = String(customMessage);
        else
            messageText = qsTr("This calendar contains new events. Please select a destination calendar:");
        selectedIndex = 0;
        menuIndex = 0;
        menuOpen = false;
        onAccept = cb || null;
        onCancel = cancelCb || null;
        visible = true;
    }

    function dismiss() {
        const cancel = onCancel;
        menuOpen = false;
        visible = false;
        onAccept = null;
        onCancel = null;
        if (cancel)
            cancel();
    }

    function submit() {
        const cb = onAccept;
        const idx = selectedIndex;
        const chosen = calendars[idx];
        menuOpen = false;
        visible = false;
        onAccept = null;
        onCancel = null;
        if (cb)
            cb(idx, chosen);
    }

    function openMenu() {
        if (!calendars || calendars.length === 0) return;
        menuIndex = Math.max(0, Math.min(calendars.length - 1, selectedIndex));
        menuOpen = true;
        calPopupBtn.forceActiveFocus();
    }

    function pickMenuIndex(idx) {
        if (!calendars || idx < 0 || idx >= calendars.length) return;
        selectedIndex = idx;
        menuIndex = idx;
        menuOpen = false;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (sheet.menuOpen)
                    sheet.menuOpen = false;
            }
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
        width: 347
        height: 192
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt title (18, 20, 311×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 307
            height: 16
            text: sheet.titleText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // 11pt description (20, 56, 304×28)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 56
            width: 304
            height: 30
            text: sheet.messageText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            lineHeight: 1.04
            renderType: Text.NativeRendering
        }

        // Destination calendar popup (20, 104, 307×24, r=7)
        Rectangle {
            id: calPopupBtn
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 104
            width: 307
            height: 24
            radius: 7
            color: (popMa.pressed || sheet.menuOpen) ? sheet.ctrlPressed : sheet.ctrlFill
            activeFocusOnTab: true
            Accessible.role: Accessible.ComboBox
            Accessible.name: qsTr("Destination calendar")

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 22
                y: 0
                height: parent.height
                text: sheet.labelOf(sheet.calendars[sheet.selectedIndex])
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }

            Canvas {
                anchors.right: parent.right
                anchors.rightMargin: 8
                y: 6
                width: 12
                height: 12
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.35;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(3.2, 4.5);
                    c.lineTo(6.0, 1.8);
                    c.lineTo(8.8, 4.5);
                    c.moveTo(3.2, 7.5);
                    c.lineTo(6.0, 10.2);
                    c.lineTo(8.8, 7.5);
                    c.stroke();
                }
            }

            MouseArea {
                id: popMa
                objectName: "addEventsCalPopup"
                anchors.fill: parent
                onClicked: {
                    if (sheet.menuOpen)
                        sheet.menuOpen = false;
                    else
                        sheet.openMenu();
                }
            }

            Keys.onSpacePressed: (ev) => {
                if (!sheet.menuOpen) sheet.openMenu();
                else sheet.pickMenuIndex(sheet.menuIndex);
                ev.accepted = true;
            }
        }

        // Cancel button (159, 148, 78×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 159
            y: 148
            width: 78
            height: 24
            radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; objectName: "addEventsCancelBtn"; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (249, 148, 78×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 249
            y: 148
            width: 78
            height: 24
            radius: 7
            color: okMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: qsTr("OK")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; objectName: "addEventsOkBtn"; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    // Real dropdown popup menu (sibling of card so long calendar lists aren't clipped)
    Rectangle {
        id: calMenu
        objectName: "addEventsCalMenu"
        visible: sheet.menuOpen && !sheet.matchNib
        z: 10
        anchors.left: card.left
        anchors.leftMargin: 20
        y: card.y + 130
        width: 307
        height: Math.min(200, (sheet.calendars ? sheet.calendars.length : 0) * 24 + 8)
        radius: 8
        color: sheet.dark ? "#2c2a2a" : "#ffffff"
        border.width: 1
        border.color: sheet.dark ? "#4a4848" : "#d0d0d0"
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 4
            contentHeight: menuCol.implicitHeight
            clip: true
            Column {
                id: menuCol
                width: parent.width
                Repeater {
                    model: sheet.calendars
                    Rectangle {
                        required property int index
                        required property var modelData
                        objectName: "addEventsMenuItem_" + index
                        width: menuCol.width
                        height: 24
                        radius: 5
                        color: sheet.menuIndex === index
                            ? sheet.accentBlue
                            : "transparent"
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            width: 14
                            height: parent.height
                            text: sheet.selectedIndex === index ? "✓" : ""
                            color: sheet.menuIndex === index ? "#ffffff" : sheet.btnInk
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            verticalAlignment: Text.AlignVCenter
                            renderType: Text.NativeRendering
                        }
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 24
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            height: parent.height
                            text: sheet.labelOf(modelData)
                            color: sheet.menuIndex === index ? "#ffffff" : sheet.btnInk
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: sheet.menuIndex = index
                            onClicked: sheet.pickMenuIndex(index)
                        }
                    }
                }
            }
        }
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.menuOpen)
                sheet.menuOpen = false;
            else
                sheet.dismiss();
        }
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.menuOpen)
                sheet.pickMenuIndex(sheet.menuIndex);
            else
                sheet.submit();
        }
    }
    Shortcut {
        sequence: "Down"
        enabled: sheet.visible && sheet.menuOpen && !sheet.matchNib
        onActivated: {
            if (sheet.calendars && sheet.calendars.length > 0)
                sheet.menuIndex = Math.min(sheet.calendars.length - 1, sheet.menuIndex + 1);
        }
    }
    Shortcut {
        sequence: "Up"
        enabled: sheet.visible && sheet.menuOpen && !sheet.matchNib
        onActivated: {
            if (sheet.calendars && sheet.calendars.length > 0)
                sheet.menuIndex = Math.max(0, sheet.menuIndex - 1);
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (menuOpen) menuOpen = false;
        else dismiss();
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.menuOpen
        target: card
    }
}
