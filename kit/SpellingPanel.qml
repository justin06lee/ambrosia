import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Shared macOS Spelling and Grammar panel (⌘:), pixel-matched to macOS 27.3
// Golden Gate AppKit.framework NSSpellChecker.nib (431×265 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool allButtonsActive: false
    implicitWidth: 431
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242323" : "#ffffff"

    property string word: ""
    onWordChanged: if (wordInput.text !== word) wordInput.text = word
    property string grammarDetail: ""
    property var guesses: []
    property int selectedGuess: -1
    property string language: qsTr("Automatic by Language")
    property string languageCode: ""
    property var languages: [{ code: "", name: qsTr("Automatic by Language") }]
    property bool checkGrammar: false

    signal changeClicked()
    signal findNextClicked()
    signal ignoreClicked()
    signal learnClicked()
    signal defineClicked()
    signal guessClicked()
    signal languageSelected(string code, string name)

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#383737" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#242424"
    readonly property color disabledFill: dark ? "#2e2d2d" : "#f6f6f6"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#313030" : "#eeeeee")
    readonly property color boxFill: dark ? "#242323" : "#ffffff"
    readonly property color boxBorder: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#848280" : "#787878")
        : (dark ? "#3a3a3a" : "#e8e8e8")
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    component SpellBtn: Rectangle {
        id: sBtn
        property string label: ""
        property bool active: true
        signal clicked()
        anchors.left: parent.left
        anchors.leftMargin: 309.5
        width: 101.5; height: 20; radius: 5
        color: !active ? root.disabledFill : (btnMouse.pressed ? (root.dark ? "#4a4848" : "#dcdcdc") : root.ctrlFill)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.fieldBorder
        activeFocusOnTab: active
        Accessible.role: Accessible.Button
        Accessible.name: sBtn.label
        Keys.onSpacePressed: event => { if (sBtn.active) { sBtn.clicked(); event.accepted = true; } }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sBtn.active) { sBtn.clicked(); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sBtn.active) { sBtn.clicked(); event.accepted = true; } }
        Rectangle {
            visible: sBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: sBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: parent.label
            color: parent.active ? root.ctrlInk : root.disabledInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: btnMouse
            anchors.fill: parent
            enabled: parent.active
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.clicked()
        }
    }

    // Misspelled word text field
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 19
        y: 9; width: 277.5; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Rectangle {
            visible: wordInput.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: 10
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }

        TextInput {
            id: wordInput
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 0; height: 26
            horizontalAlignment: TextInput.AlignLeft
            text: root.word
            onTextChanged: root.word = text
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Misspelled word")
            onAccepted: root.changeClicked()
            Keys.onUpPressed: {
                if (root.guesses.length > 0)
                    root.selectedGuess = Math.max(0, (root.selectedGuess < 0 ? 0 : root.selectedGuess) - 1);
            }
            Keys.onDownPressed: {
                if (root.guesses.length > 0)
                    root.selectedGuess = Math.min(root.guesses.length - 1, root.selectedGuess + 1);
            }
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
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        mouse.accepted = true;
                        wordInput.forceActiveFocus();
                        spellWordCtxMenu.open();
                    }
                }
            }
            Platform.Menu {
                id: spellWordCtxMenu
                Platform.MenuItem { text: qsTr("Cut"); enabled: wordInput.selectedText.length > 0; onTriggered: wordInput.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: wordInput.selectedText.length > 0; onTriggered: wordInput.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: wordInput.canPaste; onTriggered: wordInput.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: wordInput.text.length > 0; onTriggered: wordInput.selectAll() }
            }
        }
    }

    // Grammar detail box (macOS 27.3 hides the grammar box when no grammar detail is present)
    Rectangle {
        visible: root.grammarDetail.length > 0
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 42; width: 275.5; height: 60
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Text {
            anchors.fill: parent
            anchors.margins: 6
            horizontalAlignment: Text.AlignLeft
            text: root.grammarDetail
            textFormat: Text.PlainText
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            wrapMode: Text.Wrap
        }
    }

    // Suggestions list box
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 110; width: 275.5; height: 111
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.guesses
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Spelling Suggestions")
            delegate: Rectangle {
                width: ListView.view.width; height: 20
                color: index === root.selectedGuess ? Theme.accent.bg : "transparent"
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: modelData
                    textFormat: Text.PlainText
                    color: index === root.selectedGuess ? "#ffffff" : root.labelInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedGuess = index
                    onDoubleClicked: {
                        root.selectedGuess = index;
                        root.changeClicked();
                    }
                }
            }
        }
    }

    // Language popup
    Rectangle {
        id: langPop
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 229; width: 275.5; height: 20; radius: 5
        color: langArea.pressed ? (root.dark ? "#4a4848" : "#dcdcdc") : root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.fieldBorder
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: qsTr("Spelling Language")
        Accessible.description: root.language
        Keys.onSpacePressed: event => { langMenu.open(langPop); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } langMenu.open(langPop); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } langMenu.open(langPop); event.accepted = true; }
        Keys.onDownPressed: event => { langMenu.open(langPop); event.accepted = true; }
        Keys.onUpPressed: event => { langMenu.open(langPop); event.accepted = true; }
        Rectangle {
            visible: langPop.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: langPop.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 0; height: 20
            horizontalAlignment: Text.AlignLeft
            text: root.language
            elide: Text.ElideRight
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6.5
            y: 4.5; width: 10; height: 11
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 6.8); ctx.lineTo(5.0, 9.2); ctx.lineTo(7.5, 6.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: langArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: langMenu.open(langPop)
        }
        Platform.Menu {
            id: langMenu
            Instantiator {
                model: root.languages
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    checkable: true
                    checked: root.languageCode === modelData.code
                    onTriggered: {
                        root.languageCode = modelData.code;
                        root.language = modelData.name;
                        root.languageSelected(modelData.code, modelData.name);
                    }
                }
                onObjectAdded: (index, object) => langMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => langMenu.removeItem(object)
            }
        }
    }

    // Right button column
    SpellBtn { y: 13; label: qsTr("Change"); active: true; onClicked: root.changeClicked() }
    SpellBtn { y: 43; label: qsTr("Find Next"); active: true; onClicked: root.findNextClicked() }
    SpellBtn { y: 111; label: qsTr("Ignore"); active: root.allButtonsActive || root.word !== ""; onClicked: root.ignoreClicked() }
    SpellBtn { y: 141; label: qsTr("Learn"); active: root.allButtonsActive || root.word !== ""; onClicked: root.learnClicked() }
    SpellBtn { y: 171; label: qsTr("Define"); active: root.allButtonsActive || root.word !== ""; onClicked: root.defineClicked() }
    SpellBtn { y: 201; label: qsTr("Guess"); active: root.allButtonsActive || root.word !== ""; onClicked: root.guessClicked() }

    // Check grammar small checkbox
    Item {
        id: checkGrammarRow
        anchors.left: parent.left
        anchors.leftMargin: 309.5
        y: 232; width: 110; height: 14
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: qsTr("Check grammar")
        Accessible.checked: root.checkGrammar
        Keys.onSpacePressed: event => { root.checkGrammar = !root.checkGrammar; event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.checkGrammar = !root.checkGrammar; event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.checkGrammar = !root.checkGrammar; event.accepted = true; }

        Rectangle {
            anchors.left: parent.left
            width: 14; height: 14; radius: 3.5
            color: root.checkGrammar ? root.checkOnFill : root.checkOffFill
            Rectangle {
                visible: checkGrammarRow.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 6.5
                color: "transparent"
                border.width: 2.5
                border.color: root.focusRing
            }
            Canvas {
                visible: root.checkGrammar
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: parent.right
            y: 0; height: 14
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: qsTr("Check grammar")
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.checkGrammar = !root.checkGrammar }
    }

    FocusTrap {
        active: root.visible
        target: root
    }
}
