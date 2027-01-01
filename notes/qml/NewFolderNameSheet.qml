import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// New Folder sheet, pixel-matched to macOS 27.3 Notes'
// ICMLegacyFolderNameSheetController.nib (400×136 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 400
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight

    property string folderName: qsTr("New Folder")
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dadada"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(initial, cb) {
        folderName = initial || qsTr("New Folder");
        onAccept = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    function submit() {
        const cb = onAccept;
        const val = folderName.trim() || qsTr("New Folder");
        dismiss();
        if (cb)
            cb(val);
    }

    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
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
        width: 400
        height: 136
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

        // Bold 13pt heading "New Folder" (20, 20.5, 77×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 360
            height: 16
            text: qsTr("New Folder")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
        }

        // "Name:" label (20, 56.5, 43.5×16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 56.5
            width: 43.5
            height: 16
            text: qsTr("Name:")
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
        }

        // Outer-rim text field (70.5, 51, 310.5×26, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 70.5
            y: 51
            width: 310.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.right: parent.right
                anchors.rightMargin: 7
                y: 0.5
                height: parent.height
                text: sheet.folderName
                onTextEdited: sheet.folderName = text
                color: sheet.btnInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; newFolderMenu.open(); }
                }
                Platform.Menu {
                    id: newFolderMenu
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

        // Cancel button (212, 92, 80×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 212
            y: 92
            width: 80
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

        // OK button (300, 92, 80×24, r=7)
        Rectangle {
            id: okBtn
            anchors.left: parent.left
            anchors.leftMargin: 300
            y: 92
            width: 80
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            Keys.onSpacePressed: (event) => { sheet.submit(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.submit(); event.accepted = true; }
            Rectangle {
                visible: okBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 10
                color: "transparent"; border.width: 2.5
                border.color: sheet.dark ? "#286d9b" : "#97b7fb"
            }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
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
        initialFocus: nameInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
}
