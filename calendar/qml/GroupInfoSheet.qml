import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Calendar Group Info sheet, pixel-matched to macOS 27.3 Calendar's
// GroupInspector.nib (496×189 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    implicitWidth: 496
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight

    property string groupTitle: matchNib ? "<<do not localize>>" : "Group"
    property string groupName: ""
    onGroupNameChanged: if (nameInput.text !== groupName) nameInput.text = groupName
    property string groupDescription: ""
    onGroupDescriptionChanged: if (descEdit.text !== groupDescription) descEdit.text = groupDescription
    property var onSave: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(name, desc, cb) {
        groupTitle = name || "Group";
        groupName = name || "";
        groupDescription = desc || "";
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
        const n = groupName.trim() || groupTitle;
        const d = groupDescription;
        dismiss();
        if (cb)
            cb(n, d);
    }

    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Platform.Menu {
        id: groupInfoMenu
        property var targetField: null
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Undo"); enabled: Boolean(groupInfoMenu.targetField && groupInfoMenu.targetField.canUndo); onTriggered: groupInfoMenu.targetField.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: Boolean(groupInfoMenu.targetField && groupInfoMenu.targetField.canRedo); onTriggered: groupInfoMenu.targetField.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: Boolean(groupInfoMenu.targetField && groupInfoMenu.targetField.selectedText.length > 0); onTriggered: groupInfoMenu.targetField.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: Boolean(groupInfoMenu.targetField && groupInfoMenu.targetField.selectedText.length > 0); onTriggered: groupInfoMenu.targetField.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: Boolean(groupInfoMenu.targetField && groupInfoMenu.targetField.canPaste); onTriggered: groupInfoMenu.targetField.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: Boolean(groupInfoMenu.targetField && groupInfoMenu.targetField.text.length > 0); onTriggered: groupInfoMenu.targetField.selectAll() }
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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
        width: 496
        height: 189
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

        // 64×64 Ambrosia blue folder glyph at (20, 20)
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

        // Group heading (NSTextField x=98 + 2pt = 100, y=20, w=376, h=17)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 100
            y: 20
            width: 376
            height: 17
            text: sheet.groupTitle
            textFormat: Text.PlainText
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 14 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Name: label (x=98, y=49.5, w=74.5, AlignRight)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 98
            y: 49.5
            width: 74.5
            height: 16
            text: qsTr("Name:")
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Name outer-rim field: (181.5-1, 45-1, 294.5+2, 24+2)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 180.5
            y: 44
            width: 296.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: sheet.groupName
                onTextChanged: sheet.groupName = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                KeyNavigation.tab: descEdit
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; groupInfoMenu.targetField = nameInput; groupInfoMenu.open(); }
                }
            }
        }

        // Description: label (x=98, y=79.5, w=74.5, AlignRight)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 98
            y: 79.5
            width: 74.5
            height: 16
            text: qsTr("Description:")
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Description outer-rim multi-line field: (181.5-1, 79-1, 294.5+2, 58+2)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 180.5
            y: 78
            width: 296.5
            height: 60
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextEdit {
                id: descEdit
                anchors.fill: parent
                anchors.margins: 6
                text: sheet.groupDescription
                onTextChanged: sheet.groupDescription = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                wrapMode: TextEdit.Wrap
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; groupInfoMenu.targetField = descEdit; groupInfoMenu.open(); }
                }
            }
        }

        // Cancel button (x=320, y=145, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 320
            y: 145
            width: 72
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=404, y=145, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 404
            y: 145
            width: 72
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
