import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// File ▸ Edit Playlist Description…, pixel-matched to macOS 27.3 Music's
// PlaylistDescriptionDialog.nib (553×390 pt sheet: 34 pt bold playlist title,
// 513×270 borderless description editor, Cancel and OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card
    implicitWidth: 553
    implicitHeight: 390
    property string heading: qsTr("Playlist Description")
    property string descriptionText: ""
    signal saved(string description)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color editorFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderInk: dark ? "#898989" : "#adadad"

    function open(titleText, currentDesc) {
        heading = titleText || qsTr("Playlist Description");
        descriptionText = currentDesc || "";
        descEdit.text = descriptionText;
        visible = true;
        descEdit.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
    }

    function submit() {
        descriptionText = descEdit.text;
        visible = false;
        saved(descriptionText);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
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
        width: 553
        height: 390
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
        }

        // Large 36 pt Bold title (x=20, y=10.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 10.5; width: 513
            elide: Text.ElideRight
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 36
            font.weight: 700
            font.variableAxes: ({ opsz: 36 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Borderless scrollable description editor (x=20, y=60, w=513, h=266)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 60; width: 513; height: 266
            color: sheet.editorFill
            clip: true

            Flickable {
                anchors.fill: parent
                contentHeight: Math.max(height, descEdit.implicitHeight + 12)
                clip: true

                Text {
                    visible: descEdit.text.length === 0 && sheet.activeControls && !sheet.matchNib
                    anchors.left: parent.left; anchors.leftMargin: 2; y: 2
                    text: qsTr("Add a description for this playlist…")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: sheet.placeholderInk
                    renderType: Text.NativeRendering
                }

                TextEdit {
                    id: descEdit
                    width: parent.width
                    height: Math.max(parent.height, implicitHeight)
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    renderType: TextEdit.NativeRendering
                    color: sheet.bodyInk
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.bodyInk
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; descEditMenu.open(); }
                    }
                    Platform.Menu {
                        id: descEditMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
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
        }

        // Cancel button (x=351, y=346, w=74, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 351; y: 346; width: 74; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=459, y=346, w=74, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 459; y: 346; width: 74; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
