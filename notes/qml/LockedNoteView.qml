import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Notes

// Cover pane shown in place of the editor when a locked note is selected and
// has not yet been unlocked in this session, matching macOS Notes' centered
// lock emblem, title, optional password hint, password field, and Unlock CTA.
Item {
    id: view

    property bool dark: Look.dark
    property string noteTitle: qsTr("Locked Note")
    property string hint: ""
    property string errorText: ""
    signal unlockRequested(string password)
    onVisibleChanged: {
        if (!visible) {
            pw.text = "";
            errorText = "";
        }
    }

    readonly property color ink: dark ? "#fbfbfb" : "#1d1d1f"
    readonly property color mutedInk: dark ? "#9c9a99" : "#6e6e73"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#d4d4d4"
    readonly property color errInk: dark ? "#ff6961" : "#d70015"

    function reset(titleText, hintText) {
        noteTitle = (!titleText || titleText === "Locked Note") ? qsTr("Locked Note") : titleText;
        hint = hintText || "";
        errorText = "";
        pw.text = "";
        pw.forceActiveFocus();
    }

    function fail(msg) {
        errorText = msg || qsTr("Incorrect password. Try again.");
        pw.selectAll();
        pw.forceActiveFocus();
    }

    function tryUnlock() {
        if (pw.text.length === 0)
            return;
        view.unlockRequested(pw.text);
    }

    Rectangle {
        anchors.fill: parent
        color: view.dark ? "#1e1e1e" : Look.noteFill
    }

    Column {
        anchors.centerIn: parent
        width: 300
        spacing: 12

        Item {
            width: 56
            height: 56
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                anchors.fill: parent
                radius: 28
                color: view.dark ? "#2f2d2c" : "#f2f1ef"
            }
            Glyph {
                anchors.centerIn: parent
                name: "lock"
                size: 28
                color: Look.tint
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: qsTr("This note is locked.")
            font.family: Theme.uiFont
            font.pixelSize: 18
            font.weight: 700
            color: view.ink
            renderType: Text.NativeRendering
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: view.hint !== ""
                ? ("Enter the password for “" + view.noteTitle + "” (Hint: " + view.hint + ")")
                : ("Enter the password to view “" + view.noteTitle + "”.")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: view.mutedInk
            renderType: Text.NativeRendering
        }

        Rectangle {
            width: 240
            height: 28
            radius: 7
            anchors.horizontalCenter: parent.horizontalCenter
            color: view.fieldFill
            border.width: 1
            border.color: pw.activeFocus ? Look.tint : view.fieldRim

            TextInput {
                id: pw
                anchors.fill: parent
                anchors.leftMargin: 9
                anchors.rightMargin: 9
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: view.ink
                selectionColor: Theme.textHighlight
                selectedTextColor: view.ink
                selectByMouse: true
                clip: true
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Note password")
                Accessible.passwordEdit: true
                onTextEdited: view.errorText = ""
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } view.tryUnlock(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } view.tryUnlock(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } pw.text = ""; view.errorText = ""; }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        pw.text = "";
                        view.errorText = "";
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { pw.forceActiveFocus(); pwMenu.open(); mouse.accepted = true; }
                }
                Platform.Menu {
                    id: pwMenu
                    onAboutToShow: { const w = pw.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
                    onAboutToHide: { const w = pw.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: pw.canPaste; onTriggered: pw.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: pw.text.length > 0; onTriggered: pw.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: pw.text.length > 0; onTriggered: { pw.text = ""; view.errorText = ""; } }
                }

                Text {
                    visible: pw.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Enter Password")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: view.mutedInk
                    renderType: Text.NativeRendering
                }
            }
        }

        Text {
            visible: view.errorText !== ""
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: view.errorText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: view.errInk
            renderType: Text.NativeRendering
        }

        Rectangle {
            id: unlockBtn
            width: 108
            height: 28
            radius: 14
            anchors.horizontalCenter: parent.horizontalCenter
            color: pw.text.length === 0
                ? (view.dark ? "#302f2e" : "#ecebea")
                : unlockMa.pressed ? "#0066d6" : "#017aff"
            activeFocusOnTab: pw.text.length > 0
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Unlock note")
            Keys.onPressed: (event) => {
                if (pw.text.length > 0 && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                    view.tryUnlock();
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: unlockBtn.activeFocus && unlockBtn.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2
                radius: 16; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
            }
            Text {
                anchors.centerIn: parent
                text: qsTr("Unlock")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 500
                color: pw.text.length === 0 ? view.mutedInk : "#ffffff"
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: unlockMa
                anchors.fill: parent
                enabled: pw.text.length > 0
                onClicked: view.tryUnlock()
            }
        }
    }
}
