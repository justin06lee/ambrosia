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
                x: Look.boxPadding
                y: Look.boxPadding
                spacing: 8
                Label { text: qsTr("Key repeat rate") }
                Slider {
                    trackWidth: 214
                    ticks: 8
                    snaps: true
                    captions: [qsTr("Off"), qsTr("Fast")]
                    value: Keyboard.repeatStep / 7
                    onMoved: (value) => Keyboard.repeatStep = Math.round(value * 7)
                    Label {
                        x: 28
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
                x: 244
                y: Look.boxPadding
                spacing: 8
                Label { text: qsTr("Delay until repeat") }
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
                x: Look.boxPadding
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
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Do Nothing"), value: "none" },
                    { text: qsTr("Change Input Source"), value: "input" },
                    { text: qsTr("Show Emoji & Symbols"), value: "emoji" },
                    { text: qsTr("Start Dictation"), value: "dictation" },
                ]
                current: Preferences.all.globeKeyAction ?? "emoji"
                onChosen: (v) => Preferences.set("globeKeyAction", v)
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                x: Look.boxPadding
                y: 10.5
                width: navSwitch.x - x - 6
                spacing: 2
                Label { text: qsTr("Keyboard navigation") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Use keyboard navigation to move focus between controls. Press the Tab key to move focus forward and Shift Tab to move focus backward.")
                }
            }
            Switch {
                id: navSwitch
                x: parent.width - Look.boxPadding - width
                y: 10.5
                checked: Preferences.all.keyboardNavigation ?? false
                onToggled: Preferences.set("keyboardNavigation", !checked)
            }
        }
        Item {
            width: parent.width
            height: 44
            PushButton {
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
                x: Look.boxPadding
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
            width: parent.width
            height: 47.5
            Glyph {
                x: 9.5
                anchors.verticalCenter: parent.verticalCenter
                name: "microphone"
                size: 24
                color: Theme.color.label.secondary
            }
            Label {
                x: 38
                anchors.verticalCenter: parent.verticalCenter
                width: dictSwitch.x - x - 4
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                font.pixelSize: 10
                color: Theme.color.label.secondary
                lineHeightMode: Text.FixedHeight
                lineHeight: 13
                text: qsTr("Use Dictation wherever you can type text. To start dictating, use the shortcut or select Start Dictation from the Edit menu.")
            }
            Switch {
                id: dictSwitch
                x: parent.width - Look.boxPadding - width
                y: 7.5
                checked: Preferences.all.dictationEnabled ?? false
                onToggled: Preferences.set("dictationEnabled", !checked)
            }
        }
        Item {
            width: parent.width
            height: 44
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Languages")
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
                    text: Preferences.all.dictationLanguage ?? qsTr("English (United States)")
                }
                PushButton {
                    text: qsTr("Edit…")
                    onClicked: dictLangSheet.open = true
                }
            }
        }
        Item {
            readonly property bool noMic: Sound.inputs.length === 0
            width: parent.width
            height: noMic ? 52 : 37.5
            Column {
                x: Look.boxPadding
                y: parent.noMic ? 9.5 : (parent.height - height) / 2 - 0.5
                spacing: 2
                Label {
                    text: qsTr("Microphone source")
                }
                Row {
                    visible: parent.parent.noMic
                    spacing: 5
                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "warningTri"
                        size: 14.5
                        color: Look.dark ? "#ffd60a" : "#f5b800"
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                        text: qsTr("No microphone was found.")
                    }
                }
            }
            PopUpButton {
                x: parent.width - Look.boxPadding - width
                y: parent.noMic ? 6.5 : (parent.height - height) / 2 - 0.5
                items: {
                    const out = [{ text: qsTr("Automatic"), value: "auto" }];
                    for (let i = 0; i < Sound.inputs.length; i++) {
                        const dev = Sound.inputs[i];
                        out.push({ text: dev.title || dev.name, value: dev.name });
                    }
                    return out;
                }
                current: {
                    const saved = Preferences.all.dictationMicrophone ?? "auto";
                    if (saved === "auto") return "auto";
                    return Sound.inputs.some(d => d.name === saved) ? saved : "auto";
                }
                onChosen: (value) => Preferences.set("dictationMicrophone", value)
            }
        }
        Item {
            width: parent.width
            height: 40
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Shortcut")
            }
            PopUpButton {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                items: [
                    { text: qsTr("Off"), value: "off" },
                    { text: qsTr("Press Control Key Twice"), value: "ctrl2" },
                    { text: qsTr("Press Globe Key Twice"), value: "globe2" },
                    { text: qsTr("Press Left Command Key Twice"), value: "lcmd2" },
                    { text: qsTr("Press Right Command Key Twice"), value: "rcmd2" },
                    { text: qsTr("Press Either Command Key Twice"), value: "cmd2" },
                ]
                current: Preferences.all.dictationShortcut ?? "ctrl2"
                onChosen: (value) => Preferences.set("dictationShortcut", value)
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
                    x: 10; width: 130; anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Replace")
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                    color: Theme.color.label.secondary
                }
                Text {
                    x: 150; width: parent.width - 160; anchors.verticalCenter: parent.verticalCenter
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
                        x: 10; width: 130; anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.replace
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: sel ? "#ffffff" : Theme.color.label.primary
                    }
                    Text {
                        x: 150; width: parent.width - 160; anchors.verticalCenter: parent.verticalCenter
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
                    Keys.onReturnPressed: repValField.forceActiveFocus()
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
                    Text { visible: repKeyField.text === ""; anchors.verticalCenter: parent.verticalCenter; text: qsTr("Replace"); font: repKeyField.font; color: Theme.color.label.tertiary }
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
                    Keys.onReturnPressed: replacementsSheet.addCurrent()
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
                    Text { visible: repValField.text === ""; anchors.verticalCenter: parent.verticalCenter; text: qsTr("With phrase"); font: repValField.font; color: Theme.color.label.tertiary }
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

    Sheet {
        id: dictLangSheet
        settings: page.settings
        sheetWidth: 360
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Dictation Language")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Language")
                PopUpButton {
                    items: [
                        { text: qsTr("English (United States)"), value: "English (United States)" },
                        { text: qsTr("English (United Kingdom)"), value: "English (United Kingdom)" },
                        { text: qsTr("Korean"), value: "Korean" },
                        { text: qsTr("Japanese"), value: "Japanese" },
                    ]
                    current: Preferences.all.dictationLanguage ?? "English (United States)"
                    onChosen: (v) => Preferences.set("dictationLanguage", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: dictLangSheet.accepted()
            }
        ]
    }

    KeyboardShortcutsSheet {
        id: shortcutsSheet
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
