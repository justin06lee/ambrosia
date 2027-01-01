import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Sidebar Annotations Options panel, pixel-matched to macOS 27.3 Preview's
// PVSidebarAnnotationsParams.nib (280×102 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property bool limitLines: false
    property string lineCount: "3"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color chkFill: limitLines
        ? (activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2"))
        : (dark ? "#403f3f" : "#ebebeb")
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e3e3e3" : "#343434"

    function open() {
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    implicitWidth: 280
    implicitHeight: 102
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
        MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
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
        width: 280
        height: 102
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

        MouseArea { anchors.fill: parent; onClicked: {} }

        // "Show" checkbox (x=20, y=16, 16×16) + label (x=42, y=16)
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 16
            width: 58
            height: 16

            Rectangle {
                anchors.left: parent.left
                width: 16
                height: 16
                radius: 4.5
                color: sheet.chkFill

                Canvas {
                    anchors.fill: parent
                    visible: sheet.limitLines
                    property color ink: sheet.chkMark
                    onInkChanged: requestPaint()
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink;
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
                text: qsTr("Show")
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.limitLines = !sheet.limitLines
            }
        }

        // Outer-rim numeric field (83.5-1=82.5, 12-1=11, 36+2=38, 24+2=26, radius=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 82.5
            y: 11
            width: 38
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: linesInput
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: sheet.matchNib ? "" : sheet.lineCount
                onTextChanged: sheet.lineCount = text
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
                Keys.onUpPressed: sheet.lineCount = String(Math.min(50, (parseInt(sheet.lineCount, 10) || 1) + 1))
                Keys.onDownPressed: sheet.lineCount = String(Math.max(1, (parseInt(sheet.lineCount, 10) || 1) - 1))
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; annotLinesMenu.open(); }
                }
                Platform.Menu {
                    id: annotLinesMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: linesInput.canUndo; onTriggered: linesInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: linesInput.canRedo; onTriggered: linesInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: linesInput.selectedText.length > 0; onTriggered: linesInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: linesInput.selectedText.length > 0; onTriggered: linesInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: linesInput.canPaste; onTriggered: linesInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: linesInput.text.length > 0; onTriggered: linesInput.selectAll() }
                }
            }
        }

        // "lines of note content" (NSTextField x=125.5 + 2pt = 127.5, y=16.5)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 127.5
            y: 16.5
            height: 16
            text: qsTr("lines of note content")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // Status note when unchecked (x=65.5, y=66)
        Text {
            visible: !sheet.limitLines
            anchors.left: parent.left
            anchors.leftMargin: 65.5
            y: 66
            height: 16
            text: qsTr("Showing all note content")
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
