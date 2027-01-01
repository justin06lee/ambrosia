import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Settings

// Keyboard: repeat rate & delay, globe key, keyboard navigation, shortcuts,
// Text Input (Input Sources & Text Replacements), and Dictation, as macOS 26
// System Settings lays it out.
Page {
    id: page

    Component.onCompleted: Keyboard.read()

    Box {
        Item {
            width: parent.width
            height: 75
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: Look.boxPadding
                spacing: 8
                Label { anchors.left: parent.left; text: qsTr("Key repeat rate") }
                Slider {
                    trackWidth: 214
                    ticks: 8
                    snaps: true
                    captions: [qsTr("Off"), qsTr("Fast")]
                    value: Keyboard.repeatStep / 7
                    onMoved: (value) => Keyboard.repeatStep = Math.round(value * 7)
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 36
                        y: Look.sliderKnobHeight + 2.5
                        text: qsTr("Slow")
                        style: Theme.text.caption
                        font.pixelSize: 10
                        font.weight: 400
                        color: Theme.color.label.primary
                    }
                }
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 244
                y: Look.boxPadding
                spacing: 8
                Label { anchors.left: parent.left; text: qsTr("Delay until repeat") }
                Slider {
                    trackWidth: 214
                    ticks: 6
                    snaps: true
                    captions: [qsTr("Long"), qsTr("Short")]
                    value: Keyboard.delayStep / 5
                    onMoved: (value) => Keyboard.delayStep = Math.round(value * 5)
                }
            }
        }
    }
    Box {
        FormRow {
            visible: Keyboard.backlight
            label: qsTr("Keyboard brightness")
            Slider {
                trackWidth: 188
                minGlyph: "sunLow"
                maxGlyph: "sunHigh"
                value: Keyboard.brightness
                onMoved: (value) => Keyboard.brightness = value
            }
        }
        Item {
            width: parent.width
            height: 37.5
            Row {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                spacing: 3
                Label { text: qsTr("Press") }
                Glyph {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "globeKey"
                    size: 15
                    color: Theme.color.label.primary
                }
                Label { text: qsTr("key to") }
            }
            PopUpButton {
                objectName: "kbdGlobeActionPop"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Do Nothing"), value: "none" },
                    { text: qsTr("Change Input Source"), value: "input" },
                    { text: qsTr("Show Emoji & Symbols"), value: "emoji" },
                ]
                current: {
                    const v = Preferences.all.globeKeyAction ?? "emoji";
                    return (v === "none" || v === "input" || v === "emoji") ? v : "none";
                }
                onChosen: (v) => Preferences.set("globeKeyAction", v)
            }
        }
        Item {
            objectName: "kbdNavRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: navUnavailable.left
                anchors.rightMargin: 12
                y: 10.5
                spacing: 2
                Label { width: parent.width; horizontalAlignment: Text.AlignLeft; text: qsTr("Keyboard navigation") }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Use keyboard navigation to move focus between controls. Press the Tab key to move focus forward and Shift Tab to move focus backward.")
                }
            }
            Label {
                id: navUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 44
            PushButton {
                objectName: "kbdShortcutsBtn"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Keyboard Shortcuts…")
                onClicked: shortcutsSheet.open = true
            }
        }
    }

    SectionHeading {
        text: qsTr("Text Input")
    }
    Box {
        Item {
            width: parent.width
            height: 44
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Input Sources")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    color: Theme.color.label.secondary
                    text: Keyboard.inputSources
                }
                PushButton {
                    objectName: "addInputSourceBtn"
                    text: qsTr("Add…")
                    onClicked: {
                        addInputSourceDialog.searchQuery = "";
                        addInputSourceDialog.selectedValue = "";
                        inputSourceSheet.open = true;
                    }
                }
                PushButton {
                    visible: App.hasModule("kcm_keyboard")
                    text: qsTr("Edit…")
                    onClicked: App.openModule("kcm_keyboard")
                }
            }
        }
        Item {
            width: parent.width
            height: 44
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Text Replacements…")
                onClicked: replacementsSheet.open = true
            }
        }
    }

    SectionHeading {
        text: qsTr("Dictation")
    }
    Box {
        Item {
            objectName: "kbdDictationRow"
            width: parent.width
            height: 47.5
            enabled: false
            opacity: 0.55
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 9.5
                anchors.verticalCenter: parent.verticalCenter
                name: "microphone"
                size: 24
                color: Theme.color.label.secondary
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 38
                anchors.right: dictUnavailable.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                font.pixelSize: 10
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                text: qsTr("Dictation speech-to-text is not available in Ambrosia.")
            }
            Label {
                id: dictUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            objectName: "kbdDictationLangRow"
            width: parent.width
            height: 44
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Languages")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            objectName: "kbdDictationMicRow"
            width: parent.width
            height: 37.5
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Microphone source")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            objectName: "kbdDictationShortcutRow"
            width: parent.width
            height: 40
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Shortcut")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 42.5
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("About Dictation & Privacy\u2026")
                onClicked: page.settings.showHelp("dictation-privacy")
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 35.5
        Row {
            anchors.right: parent.right
            y: 11.5
            spacing: Look.footerSpacing
            PushButton {
                onWindow: true
                text: qsTr("Change Keyboard Type\u2026")
                onClicked: if (App.hasModule("kcm_keyboard")) App.openModule("kcm_keyboard")
            }
            PushButton {
                onWindow: true
                text: qsTr("Set Up Keyboard\u2026")
                onClicked: if (App.hasModule("kcm_keyboard")) App.openModule("kcm_keyboard")
            }
            HelpButton {
                topic: "keyboard"
            }
        }
    }

    Sheet {
        id: replacementsSheet
        settings: page.settings
        sheetWidth: 440
        below: 20
        property int selectedRow: -1
        function addCurrent() {
            if (repKeyField.text.trim() !== "" && repValField.text.trim() !== "") {
                Keyboard.addTextReplacement(repKeyField.text, repValField.text);
                repKeyField.text = "";
                repValField.text = "";
                selectedRow = -1;
            }
        }
        onAccepted: {
            addCurrent();
            close();
        }
        Label {
            font.weight: 600
            text: qsTr("Text Replacements")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: qsTr("Automatically replace short phrases with longer text as you type in TextEdit and Notes.")
        }
        // Two-column macOS Text Replacements table
        Rectangle {
            width: parent.width
            height: 180
            radius: 6
            color: Theme.dark ? "#1e1e1e" : "#ffffff"
            border.width: 1
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : (Theme.dark ? "#3e3e3e" : "#dcdcdc")
            clip: true

            // Header row
            Rectangle {
                id: repHead
                width: parent.width
                height: 24
                color: Theme.dark ? "#2b2a2a" : "#f5f5f5"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 10; width: 130; anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Replace")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                    color: Theme.color.label.secondary
                }
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 150; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("With")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                    color: Theme.color.label.secondary
                }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1; color: Theme.dark ? "#3e3e3e" : "#e5e5e5"
                }
            }

            ListView {
                id: replacementsList
                anchors { left: parent.left; right: parent.right; top: repHead.bottom; bottom: parent.bottom }
                clip: true
                activeFocusOnTab: true
                Accessible.role: Accessible.List
                Accessible.name: qsTr("Text Replacements")
                Keys.onUpPressed: (event) => {
                    if (count > 0) replacementsSheet.selectedRow = replacementsSheet.selectedRow <= 0 ? 0 : replacementsSheet.selectedRow - 1;
                    event.accepted = true;
                }
                Keys.onDownPressed: (event) => {
                    if (count > 0) replacementsSheet.selectedRow = Math.min(count - 1, replacementsSheet.selectedRow + 1);
                    event.accepted = true;
                }
                Keys.onPressed: (event) => {
                    if (count <= 0) return;
                    if (event.key === Qt.Key_Home) { replacementsSheet.selectedRow = 0; event.accepted = true; }
                    else if (event.key === Qt.Key_End) { replacementsSheet.selectedRow = count - 1; event.accepted = true; }
                    else if ((event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) && replacementsSheet.selectedRow >= 0 && replacementsSheet.selectedRow < count) {
                        const row = Keyboard.textReplacements[replacementsSheet.selectedRow];
                        if (row && row.replace) Keyboard.removeTextReplacement(row.replace);
                        event.accepted = true;
                    }
                }
                model: Keyboard.textReplacements
                    ScrollKeeper { scopeKey: "replacements" }
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    readonly property bool sel: index === replacementsSheet.selectedRow
                    width: parent ? parent.width : 400
                    height: 24
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.replace + " → " + modelData.with
                    color: sel ? Theme.accent.bg : (index % 2 === 1 ? (Theme.dark ? "#242424" : "#f9f9f9") : "transparent")

                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 10; width: 130; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.replace
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: sel ? "#ffffff" : Theme.color.label.primary
                    }
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 150; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.with
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: sel ? "#ffffff" : Theme.color.label.primary
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: replacementsSheet.selectedRow = index
                    }
                }
            }
        }
        // Inline Add / Remove bar
        Row {
            width: parent.width
            spacing: 8
            Rectangle {
                width: 126; height: 24; radius: 5
                color: Theme.dark ? "#171717" : "#ffffff"
                border.width: 1
                border.color: repKeyField.activeFocus ? Theme.accent.bg
                    : Theme.increaseContrast ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                    : Theme.showBorders ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : (Theme.dark ? "#3f3e3e" : "#d8d8d8")
                TextInput {
                    id: repKeyField
                    anchors { fill: parent; leftMargin: 7; rightMargin: 7 }
                    verticalAlignment: TextInput.AlignVCenter
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Replace")
                    font.family: Theme.uiFont; font.pixelSize: 12
                    color: Theme.color.label.primary; selectionColor: Theme.textHighlight; selectedTextColor: Theme.color.label.primary
                    clip: true; selectByMouse: true; activeFocusOnTab: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } repValField.forceActiveFocus(); }
                    Keys.onTabPressed: repValField.forceActiveFocus()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; repKeyMenu.open(); }
                    }
                    Platform.Menu {
                        id: repKeyMenu
                        onAboutToShow: page.settings.menusOpen += 1
                        onAboutToHide: page.settings.menusOpen = Math.max(0, page.settings.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Cut"); enabled: repKeyField.selectedText.length > 0; onTriggered: repKeyField.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: repKeyField.selectedText.length > 0; onTriggered: repKeyField.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: repKeyField.canPaste; onTriggered: repKeyField.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: repKeyField.text.length > 0; onTriggered: repKeyField.selectAll() }
                    }
                    Text { visible: repKeyField.text === ""; anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Replace"); font: repKeyField.font; color: Theme.color.label.tertiary }
                }
            }
            Rectangle {
                width: parent.width - 126 - 68 - 24; height: 24; radius: 5
                color: Theme.dark ? "#171717" : "#ffffff"
                border.width: 1
                border.color: repValField.activeFocus ? Theme.accent.bg
                    : Theme.increaseContrast ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                    : Theme.showBorders ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : (Theme.dark ? "#3f3e3e" : "#d8d8d8")
                TextInput {
                    id: repValField
                    anchors { fill: parent; leftMargin: 7; rightMargin: 7 }
                    verticalAlignment: TextInput.AlignVCenter
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("With")
                    font.family: Theme.uiFont; font.pixelSize: 12
                    color: Theme.color.label.primary; selectionColor: Theme.textHighlight; selectedTextColor: Theme.color.label.primary
                    clip: true; selectByMouse: true; activeFocusOnTab: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } replacementsSheet.addCurrent(); }
                    Keys.onBacktabPressed: repKeyField.forceActiveFocus()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; repValMenu.open(); }
                    }
                    Platform.Menu {
                        id: repValMenu
                        onAboutToShow: page.settings.menusOpen += 1
                        onAboutToHide: page.settings.menusOpen = Math.max(0, page.settings.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Cut"); enabled: repValField.selectedText.length > 0; onTriggered: repValField.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: repValField.selectedText.length > 0; onTriggered: repValField.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: repValField.canPaste; onTriggered: repValField.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: repValField.text.length > 0; onTriggered: repValField.selectAll() }
                    }
                    Text { visible: repValField.text === ""; anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: qsTr("With phrase"); font: repValField.font; color: Theme.color.label.tertiary }
                }
            }
            PushButton {
                minimumWidth: 28
                text: "+"
                enabled: repKeyField.text.trim() !== "" && repValField.text.trim() !== ""
                onClicked: replacementsSheet.addCurrent()
            }
            PushButton {
                minimumWidth: 28
                text: "−"
                enabled: replacementsSheet.selectedRow >= 0 && replacementsSheet.selectedRow < Keyboard.textReplacements.length
                onClicked: {
                    const row = Keyboard.textReplacements[replacementsSheet.selectedRow];
                    if (row) Keyboard.removeTextReplacement(row.replace);
                    replacementsSheet.selectedRow = -1;
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: replacementsSheet.accepted()
            }
        ]
    }

    KeyboardShortcutsSheet {
        id: shortcutsSheet
        objectName: "kbdShortcutsSheet"
        settings: page.settings
    }

    Sheet {
        id: inputSourceSheet
        objectName: "inputSourceSheetHost"
        settings: page.settings
        sheetWidth: 523
        chromeless: true
        onAccepted: addInputSourceDialog.submit()
        AddInputSourceSheet {
            id: addInputSourceDialog
            objectName: "addInputSourceSheet"
            hostedInSheet: true
            dark: Look.dark
            items: Keyboard.availableInputSources
            onSourceAdded: (code) => {
                Keyboard.addInputSource(code);
                inputSourceSheet.close();
            }
            onCancelled: inputSourceSheet.close()
        }
    }
}
