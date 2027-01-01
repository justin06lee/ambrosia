import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// macOS 27.3 Golden Gate Calendar Quick Event popover (toolbar + button):
// natural-language input ("Lunch with Alex tomorrow at 12:30pm for 45 min")
// with live parsed summary preview (date, time/all-day, duration, location).
Item {
    id: pop

    required property var window
    property bool open: false
    property real anchorX: 140
    property real anchorY: 50
    property int defaultDuration: 60
    property bool hour24: false

    signal submitted(var parsed)

    readonly property color bgColor: Theme.dark ? "#2c2a29" : "#ffffff"
    readonly property color rimColor: Theme.increaseContrast ? (Theme.dark ? "#8c8a88" : "#8c8c8c") : (Theme.dark ? "#474544" : "#dcdcdc")
    readonly property color fieldBg: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#8c8b8b" : "#8c8c8c") : (Theme.dark ? "#3b3a3a" : "#d6d6d6")
    readonly property color previewBg: Theme.dark ? "#353332" : "#f5f5f5"
    readonly property color inkPrimary: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: Theme.dark ? "#a8a6a5" : "#6b6b6b"
    readonly property color focusRing: Theme.dark ? "#2b6f9e" : "#93b3f7"
    readonly property color accentInk: Theme.accentName === "blue" ? (Theme.dark ? "#0a84ff" : "#007aff") : Theme.accent.bg

    readonly property var parsed: {
        const trimmed = input.text.trim();
        if (trimmed === "")
            return null;
        if (!Prefs.recognizeEventDetails) {
            return {
                title: trimmed,
                day: (window && window.day) ? window.day : Logic.dayOf(Date.now()),
                time: "",
                duration: defaultDuration,
                allDay: true,
                location: ""
            };
        }
        return Logic.parseQuickEvent(input.text, Date.now(), defaultDuration, qsTr("New Event"));
    }

    function showAt(ax, ay) {
        anchorX = ax;
        anchorY = ay;
        input.text = "";
        open = true;
        Qt.callLater(() => input.forceActiveFocus());
    }

    function dismiss() {
        open = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function commit() {
        if (!parsed) {
            dismiss();
            return;
        }
        const result = parsed;
        open = false;
        submitted(result);
    }

    visible: open
    anchors.fill: parent
    z: 35

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: pop.dismiss()
    }

    Rectangle {
        id: card
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        x: Math.max(12, Math.min(parent.width - width - 12, Theme.isRtl ? (pop.anchorX - width + 24) : (pop.anchorX - 24)))
        y: pop.anchorY
        width: 312
        height: col.implicitHeight + 24
        radius: 14
        color: pop.bgColor
        border.width: 1
        border.color: pop.rimColor
        Accessible.role: Accessible.Dialog
        Accessible.name: qsTr("Create Quick Event")

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.20
            shadowBlur: 0.9
            shadowVerticalOffset: 8
            blurMax: 36
        }

        MouseArea { anchors.fill: parent }

        Column {
            id: col
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 12
            spacing: 8

            // Natural-language input field
            Rectangle {
                width: parent.width
                height: 28
                radius: 7
                color: pop.fieldBg
                border.width: 1
                border.color: input.activeFocus ? "transparent" : pop.fieldRim

                Rectangle {
                    visible: input.activeFocus
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: parent.radius + 2
                    color: "transparent"
                    border.width: 2.5
                    border.color: pop.focusRing
                }

                Text {
                    visible: input.text === ""
                    anchors.left: parent.left
                    anchors.leftMargin: 9
                    anchors.right: parent.right
                    anchors.rightMargin: 9
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Movie at 7pm on Friday")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: pop.inkSecondary
                }

                TextInput {
                    id: input
                    anchors.left: parent.left
                    anchors.leftMargin: 9
                    anchors.right: parent.right
                    anchors.rightMargin: 9
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: pop.inkPrimary
                    selectionColor: Theme.textHighlight
                    selectedTextColor: pop.inkPrimary
                    selectByMouse: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Quick Event")
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } pop.commit(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } pop.commit(); }
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } pop.dismiss(); }
                    Keys.onPressed: (event) => {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                            pop.dismiss();
                            event.accepted = true;
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; quickEventMenu.open(); }
                    }
                    Platform.Menu {
                        id: quickEventMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: input.canUndo; onTriggered: input.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: input.canRedo; onTriggered: input.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
                    }
                }
            }

            // Live parsed summary preview
            Rectangle {
                visible: pop.parsed !== null
                width: parent.width
                height: previewCol.implicitHeight + 14
                radius: 8
                color: pop.previewBg

                Column {
                    id: previewCol
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    y: 7
                    spacing: 3

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: pop.parsed ? pop.parsed.title : ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: pop.inkPrimary
                    }
                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: {
                            if (!pop.parsed) return "";
                            var p = pop.parsed;
                            var dayStr = Logic.dayLabel(p.day);
                            if (p.allDay)
                                return qsTr("%1 · All-day").arg(dayStr);
                            var end = Logic.plus({ date: p.day, time: p.time }, p.duration);
                            return dayStr + " · " + Logic.timeText(p.time, pop.hour24) + " – " + Logic.timeText(end.time, pop.hour24);
                        }
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: pop.accentInk
                    }
                    Text {
                        visible: pop.parsed !== null && pop.parsed.location !== ""
                        width: parent.width
                        elide: Text.ElideRight
                        text: pop.parsed ? pop.parsed.location : ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: pop.inkSecondary
                    }
                }
            }
        }
    }
}
