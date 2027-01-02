import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Shared macOS Find & Replace panel, pixel-matched to macOS 27.3
// AppKit.framework NSFindPanel.nib (528×158 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 528
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string findText: ""
    onFindTextChanged: if (findField.value !== findText) findField.value = findText
    property string replaceText: ""
    onReplaceTextChanged: if (replaceField.value !== replaceText) replaceField.value = replaceText
    property string statusText: ""
    property bool ignoreCase: true
    property bool wrapAround: true
    property string matchMode: "Contains"
    property var recentFinds: []
    property var recentReplaces: []

    function rememberFind(q) {
        const s = String(q ?? "");
        if (!s) return;
        recentFinds = [s].concat(recentFinds.filter(x => x !== s)).slice(0, 12);
    }
    function rememberReplace(q) {
        const s = String(q ?? "");
        if (!s) return;
        recentReplaces = [s].concat(recentReplaces.filter(x => x !== s)).slice(0, 12);
    }

    signal replaceAllClicked()
    signal replaceClicked()
    signal replaceAndFindClicked()
    signal previousClicked()
    signal nextClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#858585" : "#7b7b7b"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8c8a8a" : "#8c8c8c") : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"
    readonly property color comboBtnFill: dark ? "#343434" : "#ededed"
    readonly property color checkOffFill: dark ? "#3f3e3e" : "#ebebeb"
    readonly property color checkOnFill: activeControls
        ? Theme.accent.bg
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")

    component ComboBoxField: Rectangle {
        id: cb
        property string value: ""
        property string accessibleName: ""
        property var history: []
        property string emptyLabel: "No Recent Searches"
        property string clearLabel: "Clear Recent Searches"
        property alias inputItem: cbInput
        signal submitted(bool shift)
        signal clearedHistory()
        onValueChanged: if (cbInput.text !== value) cbInput.text = value
        width: 411.5; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Rectangle {
            visible: cbInput.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: cb.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }

        TextInput {
            id: cbInput
            x: 8; y: 0; width: parent.width - 36; height: 26
            text: cb.value
            onTextChanged: cb.value = text
            Accessible.role: Accessible.EditableText
            Accessible.name: cb.accessibleName
            color: root.ctrlInk
            selectionColor: Theme.textHighlight
            selectedTextColor: root.ctrlInk
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: TextInput.AlignVCenter
            Keys.onReturnPressed: event => { cb.submitted((event.modifiers & Qt.ShiftModifier) !== 0); event.accepted = true; }
            Keys.onEnterPressed: event => { cb.submitted((event.modifiers & Qt.ShiftModifier) !== 0); event.accepted = true; }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; cbEditMenu.open(); }
            }
            Platform.Menu {
                id: cbEditMenu
                onAboutToShow: { const w = root.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                onAboutToHide: { const w = root.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                Platform.MenuItem { text: qsTr("Undo"); enabled: Boolean(cbInput.canUndo); onTriggered: cbInput.undo() }
                Platform.MenuItem { text: qsTr("Redo"); enabled: Boolean(cbInput.canRedo); onTriggered: cbInput.redo() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: cbInput.selectedText.length > 0; onTriggered: cbInput.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: cbInput.selectedText.length > 0; onTriggered: cbInput.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: cbInput.canPaste; onTriggered: cbInput.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: cbInput.text.length > 0; onTriggered: cbInput.selectAll() }
            }
        }

        Rectangle {
            id: cbBtn
            x: 383; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: cbMouse.pressed ? (root.dark ? "#444242" : "#dcdcdc") : root.comboBtnFill
            Canvas {
                anchors.centerIn: parent
                width: 10; height: 10
                property color ink: root.ctrlInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.45
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.0, 3.8); ctx.lineTo(5.0, 6.8); ctx.lineTo(8.0, 3.8)
                    ctx.stroke()
                }
            }
            MouseArea {
                id: cbMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: historyMenu.open(cbBtn)
            }
            Platform.Menu {
                id: historyMenu
                Platform.MenuItem {
                    visible: cb.history.length === 0
                    enabled: false
                    text: String(cb.emptyLabel ?? "").replace(/&/g, "&&")
                }
                Instantiator {
                    model: cb.history
                    Platform.MenuItem {
                        required property string modelData
                        text: modelData.replace(/&/g, "&&")
                        onTriggered: {
                            cbInput.text = modelData;
                            cb.value = modelData;
                            cbInput.forceActiveFocus();
                            cbInput.selectAll();
                        }
                    }
                    onObjectAdded: (idx, obj) => historyMenu.insertItem(idx, obj)
                    onObjectRemoved: (idx, obj) => historyMenu.removeItem(obj)
                }
                Platform.MenuSeparator { visible: cb.history.length > 0 }
                Platform.MenuItem {
                    visible: cb.history.length > 0
                    text: String(cb.clearLabel ?? "").replace(/&/g, "&&")
                    onTriggered: cb.clearedHistory()
                }
            }
        }
    }

    component CheckRow: Item {
        id: chk
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: chk.label
        Accessible.checked: chk.checked
        Keys.onSpacePressed: event => { chk.toggled(); event.accepted = true; }
        Keys.onReturnPressed: event => { chk.toggled(); event.accepted = true; }
        Keys.onEnterPressed: event => { chk.toggled(); event.accepted = true; }

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: chk.checked ? root.checkOnFill : root.checkOffFill
            Rectangle {
                visible: chk.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 7.5
                color: "transparent"
                border.width: 2.5
                border.color: root.focusRing
            }
            Canvas {
                visible: chk.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 1; height: 16
            text: chk.label
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: chk.toggled() }
    }

    component ActionBtn: Rectangle {
        id: btn
        property string label: ""
        signal triggered()
        height: 24; radius: 7
        color: btnMouse.pressed ? (root.dark ? "#464444" : "#dadada") : root.ctrlFill
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: btn.label
        Keys.onSpacePressed: event => { btn.triggered(); event.accepted = true; }
        Keys.onReturnPressed: event => { btn.triggered(); event.accepted = true; }
        Keys.onEnterPressed: event => { btn.triggered(); event.accepted = true; }
        Rectangle {
            visible: btn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: btn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: btn.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { id: btnMouse; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: btn.triggered() }
    }

    Text { x: 18; y: 16; width: 72; height: 14; text: qsTr("Find:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField {
        id: findField
        x: 97.5; y: 9
        accessibleName: qsTr("Find")
        value: root.findText
        history: root.recentFinds
        emptyLabel: qsTr("No Recent Searches")
        clearLabel: qsTr("Clear Recent Searches")
        onValueChanged: root.findText = value
        onClearedHistory: root.recentFinds = []
        onSubmitted: shift => {
            root.rememberFind(root.findText);
            if (shift) root.previousClicked(); else root.nextClicked();
        }
        inputItem.KeyNavigation.tab: replaceField.inputItem
    }

    Text { x: 18; y: 48; width: 72; height: 14; text: qsTr("Replace with:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField {
        id: replaceField
        x: 97.5; y: 41
        accessibleName: qsTr("Replace with")
        value: root.replaceText
        history: root.recentReplaces
        emptyLabel: qsTr("No Recent Replacements")
        clearLabel: qsTr("Clear Recent Replacements")
        onValueChanged: root.replaceText = value
        onClearedHistory: root.recentReplaces = []
        onSubmitted: {
            root.rememberFind(root.findText);
            root.rememberReplace(root.replaceText);
            root.replaceAndFindClicked();
        }
        inputItem.KeyNavigation.backtab: findField.inputItem
    }

    Text {
        x: 18; y: 84; width: 74.5; height: 14
        text: root.statusText
        textFormat: Text.PlainText
        color: root.mutedInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    CheckRow { x: 98.5; y: 82; width: 92.5; label: qsTr("Ignore case"); checked: root.ignoreCase; onToggled: root.ignoreCase = !root.ignoreCase }
    CheckRow { x: 199; y: 82; width: 100; label: qsTr("Wrap around"); checked: root.wrapAround; onToggled: root.wrapAround = !root.wrapAround }

    Rectangle {
        id: matchModeBtn
        x: 358; y: 78; width: 150; height: 24; radius: 7
        color: root.ctrlFill
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: qsTr("Match Mode")
        Accessible.description: root.matchMode
        Keys.onSpacePressed: event => { matchModeMenu.open(matchModeBtn); event.accepted = true; }
        Keys.onReturnPressed: event => { matchModeMenu.open(matchModeBtn); event.accepted = true; }
        Keys.onEnterPressed: event => { matchModeMenu.open(matchModeBtn); event.accepted = true; }
        Keys.onDownPressed: event => { matchModeMenu.open(matchModeBtn); event.accepted = true; }
        Keys.onUpPressed: event => { matchModeMenu.open(matchModeBtn); event.accepted = true; }
        Rectangle {
            visible: matchModeBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: matchModeBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: root.matchMode === "Starts with" ? qsTr("Starts with") : (root.matchMode === "Full word" ? qsTr("Full word") : qsTr("Contains"))
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8.5
            y: 6.5; width: 10; height: 11
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.0); ctx.lineTo(5.0, 1.4); ctx.lineTo(7.8, 4.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.0); ctx.lineTo(5.0, 9.6); ctx.lineTo(7.8, 7.0)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: matchModeMenu.open(matchModeBtn)
        }
        Platform.Menu {
            id: matchModeMenu
            Platform.MenuItem { text: qsTr("Contains"); checkable: true; checked: root.matchMode === "Contains"; onTriggered: root.matchMode = "Contains" }
            Platform.MenuItem { text: qsTr("Starts with"); checkable: true; checked: root.matchMode === "Starts with"; onTriggered: root.matchMode = "Starts with" }
            Platform.MenuItem { text: qsTr("Full word"); checkable: true; checked: root.matchMode === "Full word"; onTriggered: root.matchMode = "Full word" }
        }
    }

    ActionBtn { x: 20; y: 118; width: 91; label: qsTr("Replace All"); onTriggered: { root.rememberFind(root.findText); root.rememberReplace(root.replaceText); root.replaceAllClicked(); } }
    ActionBtn { x: 119; y: 118; width: 72.5; label: qsTr("Replace"); onTriggered: { root.rememberFind(root.findText); root.rememberReplace(root.replaceText); root.replaceClicked(); } }
    ActionBtn { x: 198.5; y: 118; width: 115; label: qsTr("Replace & Find"); onTriggered: { root.rememberFind(root.findText); root.rememberReplace(root.replaceText); root.replaceAndFindClicked(); } }
    ActionBtn { x: 347; y: 118; width: 76.5; label: qsTr("Previous"); onTriggered: { root.rememberFind(root.findText); root.previousClicked(); } }
    ActionBtn { x: 431.5; y: 118; width: 76.5; label: qsTr("Next"); onTriggered: { root.rememberFind(root.findText); root.nextClicked(); } }
}
