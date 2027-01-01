import QtQuick
import QtQuick.Window
import Ambrosia

// Floating macOS "Spelling and Grammar" utility window (⌘:), wrapping the
// pixel-matched kit/SpellingPanel (431×265) under a 24 pt AppKit utility
// title bar. Shared by TextEdit and Notes (and any app with kit/spelling.h).
Window {
    id: win

    required property var owner
    property var edit: null
    property var spelling: null
    property bool readOnly: false
    property var revealFn: null
    property bool dark: Theme.dark
    property bool forceActive: false

    readonly property int titleBar: 24
    readonly property bool looksActive: active || forceActive

    title: qsTr("Spelling and Grammar")
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 431
    height: 265 + titleBar
    minimumWidth: 431
    maximumWidth: 431
    minimumHeight: 265 + titleBar
    maximumHeight: 265 + titleBar
    color: "transparent"

    property int hitStart: -1
    property int hitLength: 0
    property string hitWord: ""
    property bool syncingGuess: false

    function findNext() {
        if (!win.edit || !win.spelling)
            return;
        const found = win.spelling.next(win.edit.selectionEnd);
        if (found.start === undefined) {
            win.hitStart = -1;
            win.hitLength = 0;
            win.hitWord = "";
            panel.word = "";
            panel.guesses = [];
            panel.selectedGuess = -1;
            return;
        }
        win.edit.select(found.start, found.start + found.length);
        if (typeof win.revealFn === "function")
            win.revealFn();
        const info = win.spelling.wordAt(found.start);
        win.hitStart = found.start;
        win.hitLength = found.length;
        win.hitWord = info.word ?? win.edit.selectedText;
        win.syncingGuess = true;
        panel.word = win.hitWord;
        panel.guesses = info.guesses ?? [];
        panel.selectedGuess = panel.guesses.length > 0 ? 0 : -1;
        win.syncingGuess = false;
    }

    function applyChange() {
        if (win.readOnly || !win.spelling || win.hitStart < 0 || win.hitLength <= 0)
            return;
        let replacement = panel.word;
        if (replacement === win.hitWord && panel.selectedGuess >= 0 && panel.selectedGuess < panel.guesses.length)
            replacement = panel.guesses[panel.selectedGuess];
        if (replacement === "")
            return;
        win.spelling.replace(win.hitStart, win.hitLength, replacement);
        findNext();
    }

    onVisibleChanged: {
        if (visible) {
            if (win.spelling && typeof win.spelling.availableLanguages === "function") {
                const langs = win.spelling.availableLanguages();
                if (langs && langs.length > 0)
                    panel.languages = langs;
                panel.languageCode = win.spelling.language ?? "";
                const cur = panel.languages.find(l => l.code === panel.languageCode);
                if (cur) panel.language = cur.name;
            }
            findNext();
        }
    }

    Connections {
        target: win.owner
        function onVisibleChanged() {
            if (win.owner && !win.owner.visible)
                win.close();
        }
    }

    Shortcut { enabled: !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: win.close() }

    Rectangle {
        anchors.fill: parent
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        radius: 14
        color: win.dark ? "#242222" : "#ffffff"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (win.dark ? "#9a9a9a" : "#444444") : (win.dark ? "#474646" : "#d8d8d8")
        clip: true

        // 24 pt AppKit utility panel bar (close light + centered 11 pt title).
        Rectangle {
            id: bar
            width: parent.width
            height: win.titleBar
            topLeftRadius: 14
            topRightRadius: 14
            color: win.dark ? "#2c2b2a" : "#ffffff"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 8
                y: 7
                spacing: 7
                HoverHandler { id: lightHover }

                Rectangle {
                    id: closeLight
                    width: 10; height: 10; radius: 5
                    readonly property bool lit: win.looksActive || lightHover.hovered
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Close")
                    color: closeLight.lit ? (win.dark ? "#d4554c" : "#de463c") : (win.dark ? "#575655" : "#f0f0f2")
                    border.width: closeLight.lit ? 0 : (win.dark ? 0.5 : 0.75)
                    border.color: win.dark ? "#6b6a69" : "#d4d3d7"
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: closeLight.lit ? (win.dark ? "#fa6a5f" : "#ff736a") : (win.dark ? "#5c5b5a" : "#f5f5f7") }
                            GradientStop { position: 0.55; color: closeLight.lit ? (win.dark ? "#f55a50" : "#fb746e") : (win.dark ? "#555453" : "#efeff1") }
                            GradientStop { position: 1.0; color: closeLight.lit ? (win.dark ? "#ef6b63" : "#f78b84") : (win.dark ? "#525150" : "#ebecef") }
                        }
                    }
                    Rectangle {
                        visible: closeLight.lit
                        x: 1.8; y: 1.15; width: 6.4; height: 2.0; radius: 1.0
                        color: win.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.30)
                    }
                    Text {
                        visible: lightHover.hovered || (Theme.differentiateWithoutColor && closeLight.lit)
                        anchors.centerIn: parent
                        text: "×"
                        font.pixelSize: 8
                        font.weight: Font.Bold
                        color: "#4c0000"
                        renderType: Text.NativeRendering
                    }
                    TapHandler { onTapped: win.close() }
                }

                Repeater {
                    model: 2
                    Rectangle {
                        width: 10; height: 10; radius: 5
                        color: win.dark ? "#575655" : "#f0f0f2"
                        border.width: win.dark ? 0.5 : 0.75
                        border.color: win.dark ? "#6b6a69" : "#d4d3d7"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 0.75
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: win.dark ? "#5c5b5a" : "#f5f5f7" }
                                GradientStop { position: 0.55; color: win.dark ? "#555453" : "#efeff1" }
                                GradientStop { position: 1.0; color: win.dark ? "#525150" : "#ebecef" }
                            }
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: win.title
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: win.looksActive ? (win.dark ? "#999999" : "#4c4c4c") : (win.dark ? "#636261" : "#b5b5b5")
                renderType: Text.NativeRendering
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
                color: (Theme.increaseContrast || Theme.showBorders) ? (win.dark ? "#7d7c7a" : "#8c8c8c") : (win.dark ? "#363634" : "#e8e8e8")
            }
        }

        SpellingPanel {
            id: panel
            y: win.titleBar
            dark: win.dark

            onSelectedGuessChanged: {
                if (!win.syncingGuess && selectedGuess >= 0 && selectedGuess < guesses.length)
                    word = guesses[selectedGuess];
            }
            onFindNextClicked: win.findNext()
            onChangeClicked: win.applyChange()
            onIgnoreClicked: {
                if (win.spelling && panel.word !== "") {
                    win.spelling.ignore(win.hitWord !== "" ? win.hitWord : panel.word);
                    win.findNext();
                }
            }
            onLearnClicked: {
                if (win.spelling && panel.word !== "") {
                    win.spelling.learn(win.hitWord !== "" ? win.hitWord : panel.word);
                    win.findNext();
                }
            }
            onLanguageSelected: (code, name) => {
                if (win.spelling) {
                    win.spelling.language = code;
                    win.findNext();
                }
            }
            onGuessClicked: {
                if (!win.spelling) return;
                let list = [];
                if (panel.word.trim() !== "" && typeof win.spelling.suggest === "function")
                    list = win.spelling.suggest(panel.word);
                else if (win.hitStart >= 0)
                    list = win.spelling.wordAt(win.hitStart).guesses ?? [];
                panel.guesses = list;
                panel.selectedGuess = list.length > 0 ? 0 : -1;
            }
            onDefineClicked: {
                const w = String(panel.word ?? "").trim().split(/\s+/)[0] ?? "";
                if (w !== "")
                    Qt.openUrlExternally("https://en.wiktionary.org/wiki/" + encodeURIComponent(w));
            }
        }
    }
}
