import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Calculator
import "mathnotes.mjs" as MathNotes

// macOS 26/27 Calculator Math Notes mode (View ▸ Math Notes, ⌘4):
// Multi-line equation & variable scratchpad with live right-aligned amber results.
Item {
    id: panel

    required property var window
    readonly property var solved: MathNotes.evaluateMathNotes(window.mathNotesText, window.look)
    readonly property int rowHeight: 26
    property bool copiedFlash: false

    Timer {
        id: copiedTimer
        interval: 1200
        onTriggered: panel.copiedFlash = false
    }
    function flashCopied() {
        copiedFlash = true;
        copiedTimer.restart();
    }

    function focusEditor() {
        editor.forceActiveFocus();
    }

    Component.onCompleted: Qt.callLater(focusEditor)

    // Subtle header row below Calculator's traffic lights & mode button
    Item {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        y: 48
        height: 28

        Text {
            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
            text: qsTr("Math Notes")
            color: "#e6e5e4"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.DemiBold
            renderType: Text.NativeRendering
        }

        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 6

            Rectangle {
                id: saveBtn
                visible: panel.window.mathNotesText.trim().length > 0
                width: saveBtnTxt.implicitWidth + 16
                height: 22
                radius: 11
                color: saveMa.containsMouse ? "#4d4a48" : "#3a3836"
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Save Math Notes")
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        panel.window.saveMathNotesAs(); event.accepted = true;
                    }
                }
                Rectangle {
                    visible: saveBtn.activeFocus && saveBtn.focusReason === Qt.TabFocusReason
                    anchors.fill: parent; anchors.margins: -2
                    radius: 13; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                }
                Text {
                    id: saveBtnTxt
                    anchors.centerIn: parent
                    text: qsTr("Save…")
                    color: "#e6e5e4"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: saveMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.window.saveMathNotesAs()
                }
            }

            Rectangle {
                id: copyBtn
                width: copyBtnTxt.implicitWidth + 16
                height: 22
                radius: 11
                color: panel.copiedFlash ? "#30d158" : (copyMa.containsMouse ? "#4d4a48" : "#3a3836")
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Copy Results")
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        panel.window.copyMathNotesResults();
                        if (panel.window.mathNotesText.trim().length > 0)
                            panel.flashCopied();
                        event.accepted = true;
                    }
                }
                Rectangle {
                    visible: copyBtn.activeFocus && copyBtn.focusReason === Qt.TabFocusReason
                    anchors.fill: parent; anchors.margins: -2
                    radius: 13; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                }
                Text {
                    id: copyBtnTxt
                    anchors.centerIn: parent
                    text: panel.copiedFlash ? qsTr("Copied") : qsTr("Copy Results")
                    color: panel.copiedFlash ? "#ffffff" : "#e6e5e4"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: copyMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        panel.window.copyMathNotesResults();
                        if (panel.window.mathNotesText.trim().length > 0)
                            panel.flashCopied();
                    }
                }
            }

            Rectangle {
                id: clrBtn
                visible: panel.window.mathNotesText.trim().length > 0
                width: clrBtnTxt.implicitWidth + 16
                height: 22
                radius: 11
                color: clrMa.containsMouse ? "#4d4a48" : "#3a3836"
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Clear Math Notes")
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        panel.window.mathNotesText = "";
                        editor.forceActiveFocus();
                        event.accepted = true;
                    }
                }
                Rectangle {
                    visible: clrBtn.activeFocus && clrBtn.focusReason === Qt.TabFocusReason
                    anchors.fill: parent; anchors.margins: -2
                    radius: 13; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                }
                Text {
                    id: clrBtnTxt
                    anchors.centerIn: parent
                    text: qsTr("Clear")
                    color: "#e6e5e4"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: clrMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        panel.window.mathNotesText = "";
                        editor.forceActiveFocus();
                    }
                }
            }
        }
    }

    // Main scratchpad well
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        y: 82
        height: parent.height - 96
        radius: 14
        color: "#1e1c1b"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: Theme.increaseContrast ? "#8e8d8b" : Theme.showBorders ? Qt.rgba(1, 1, 1, 0.36) : "#383533"
        clip: true

        Flickable {
            id: flick
            anchors { fill: parent; margins: 12 }
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            contentWidth: width
            contentHeight: Math.max(height, Math.max(editor.contentHeight, resultCol.implicitHeight) + 24)
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            // Subtle placeholder example when empty
            Text {
                visible: editor.text.length === 0
                anchors.left: parent.left
                anchors.leftMargin: 2
                anchors.right: parent.right
                anchors.rightMargin: 2
                y: 2
                text: "rent = 1850\nutilities = 140\nrent + utilities =\n(rent + utilities) * 12 ="
                color: "#5f5d5b"
                font.family: Theme.monoFont
                font.pixelSize: 14
                renderType: Text.NativeRendering
            }

            TextEdit {
                id: editor
                anchors.left: parent.left
                anchors.leftMargin: 2
                anchors.right: resultCol.left
                anchors.rightMargin: 4
                y: 2
                height: Math.max(flick.height, contentHeight + 24)
                text: panel.window.mathNotesText
                onTextChanged: {
                    if (panel.window.mathNotesText !== text)
                        panel.window.mathNotesText = text;
                }
                color: "#ecebea"
                selectionColor: "#ff9f0a"
                selectedTextColor: "#141414"
                font.family: Theme.monoFont
                font.pixelSize: 14
                wrapMode: TextEdit.NoWrap
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Math Notes")
                cursorDelegate: Rectangle {
                    width: 2
                    radius: 1
                    color: "#ff9f0a"
                    visible: editor.activeFocus && editor.cursorVisible
                }
                // Match the fixed line height of the live results gutter
                Component.onCompleted: {
                    if (editor.text !== panel.window.mathNotesText)
                        editor.text = panel.window.mathNotesText;
                }
                Connections {
                    target: panel.window
                    function onMathNotesTextChanged() {
                        if (editor.text !== panel.window.mathNotesText)
                            editor.text = panel.window.mathNotesText;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: mathMenu.open()
                }
                Platform.Menu {
                    id: mathMenu
                    onAboutToShow: panel.window.menusOpen += 1
                    onAboutToHide: panel.window.menusOpen = Math.max(0, panel.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Cut"); enabled: editor.selectedText.length > 0; onTriggered: editor.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: editor.selectedText.length > 0; onTriggered: editor.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: editor.canPaste; onTriggered: editor.paste() }
                    Platform.MenuItem { text: qsTr("Select All"); enabled: editor.text.length > 0; onTriggered: editor.selectAll() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: qsTr("Copy Math Notes Results")
                        enabled: editor.text.trim().length > 0
                        onTriggered: {
                            panel.window.copyMathNotesResults();
                            panel.flashCopied();
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Save Math Notes As…")
                        enabled: editor.text.trim().length > 0
                        onTriggered: panel.window.saveMathNotesAs()
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: qsTr("Insert Example")
                        onTriggered: {
                            const ex = "rent = 1850\nutilities = 140\nrent + utilities =\n(rent + utilities) * 12 =";
                            panel.window.mathNotesText = editor.text.trim().length === 0 ? ex : (editor.text.replace(/\n*$/, "\n\n") + ex);
                        }
                    }
                    Platform.MenuItem {
                        text: qsTr("Clear Math Notes")
                        enabled: editor.text.length > 0
                        onTriggered: panel.window.mathNotesText = ""
                    }
                    Platform.MenuSeparator {}
                    Platform.Menu {
                        title: qsTr("Speech")
                        Platform.MenuItem {
                            text: qsTr("Start Speaking")
                            enabled: (editor.selectedText.trim() || editor.text.trim()) !== ""
                            onTriggered: App.speak(editor.selectedText.trim() || MathNotes.formatNotesExport(editor.text, panel.window.look))
                        }
                        Platform.MenuItem {
                            text: qsTr("Stop Speaking")
                            onTriggered: App.stopSpeaking()
                        }
                    }
                }
            }

            // Live amber results gutter aligned to each line
            Column {
                id: resultCol
                anchors { right: parent.right; rightMargin: 2; top: parent.top; topMargin: 2 }
                width: 112

                Repeater {
                    model: panel.solved.lines

                    Item {
                        required property var modelData
                        width: resultCol.width
                        height: Math.max(18, Math.round(editorMetrics.height))

                        Text {
                            visible: parent.modelData.showInline && parent.modelData.formatted !== ""
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: parent.width
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideLeft
                            text: parent.modelData.formatted
                            color: resMa.containsMouse ? "#ffd166" : "#ff9f0a"
                            font.family: Theme.monoFont
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: resMa
                            anchors.fill: parent
                            visible: parent.modelData.showInline && parent.modelData.formatted !== ""
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                App.copy(parent.modelData.formatted);
                                panel.flashCopied();
                            }
                        }
                    }
                }
            }

            FontMetrics {
                id: editorMetrics
                font.family: Theme.monoFont
                font.pixelSize: 14
            }
        }
    }
}
