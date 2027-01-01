import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Search dialog sheet, pixel-matched to macOS 27.3 Preview's
// PVSearchPanel.nib (249×87 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string query: ""
    property var onSearch: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(initial, cb) {
        query = initial || "";
        onSearch = cb || null;
        visible = true;
        queryInput.forceActiveFocus();
        queryInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onSearch = null;
    }

    function submit() {
        const cb = onSearch;
        const q = query;
        dismiss();
        if (cb)
            cb(q);
    }

    implicitWidth: 249
    implicitHeight: 87
    width: implicitWidth
    height: implicitHeight
    visible: false
    z: 96

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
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
        width: 249
        height: 87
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

        // "Search:" right-aligned label (17, 24, 42×14, 11pt)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 17
            y: 24
            width: 42
            height: 14
            text: qsTr("Search:")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Small outer-rim text field (65, 19, 165×24, r=6)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 65
            y: 19
            width: 165
            height: 24
            radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 6.5
                anchors.right: parent.right
                anchors.rightMargin: 6.5
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                visible: sheet.query === ""
                text: sheet.matchNib ? "No Selection" : qsTr("Search")
                color: sheet.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            TextInput {
                id: queryInput
                anchors.left: parent.left
                anchors.leftMargin: 6.5
                anchors.right: parent.right
                anchors.rightMargin: 6.5
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                text: sheet.query
                onTextEdited: sheet.query = text
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; pvSearchMenu.open(); }
                }
                Platform.Menu {
                    id: pvSearchMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: queryInput.canUndo; onTriggered: queryInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: queryInput.canRedo; onTriggered: queryInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: queryInput.selectedText.length > 0; onTriggered: queryInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: queryInput.selectedText.length > 0; onTriggered: queryInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: queryInput.canPaste; onTriggered: queryInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: queryInput.text.length > 0; onTriggered: queryInput.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: queryInput.text.length > 0; onTriggered: { queryInput.text = ""; sheet.query = ""; } }
                }
            }
        }

        // Small Cancel button (101, 55, 60×20, r=5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 101
            y: 55
            width: 60
            height: 20
            radius: 5
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Small OK button (169, 55, 60×20, r=5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 169
            y: 55
            width: 60
            height: 20
            radius: 5
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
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
