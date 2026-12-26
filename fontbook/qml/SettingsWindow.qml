import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import FontBook

// Font Book's Settings, from Font Book ▸ Settings… or ⌘,: matched to live active
// macOS 27.3 Golden Gate (600×249 pt, 4 tabs: General | Sidebar | Installation | Advanced).
PreferencesWindow {
    id: settings

    wide: 600
    property bool forceFocus: false
    title: tabs[current]?.title ?? "Settings"
    strip: dark ? "#2d2d2c" : "#ffffff"
    ground: dark ? "#242323" : "#ffffff"
    hairline: dark ? "#383636" : "#e8e8e8"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e9e9e9"
    readonly property color checkOff: dark ? "#3f3e3d" : "#e9e9e9"
    readonly property color btnFill: dark ? "#383737" : "#efefef"

    tabs: [
        { title: "General", glyph: "gear", page: general },
        { title: "Sidebar", glyph: "sidebar", page: sidebar },
        { title: "Installation", glyph: "install", page: installation },
        { title: "Advanced", glyph: "gears", page: advanced },
    ]

    component Name: Text {
        property real mid
        property real rightEdge: 312
        x: rightEdge - implicitWidth
        y: mid - height / 2 + 0.5
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(13)
        font.variableAxes: Theme.axesFor(13, settings.dark)
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 160.5
            PrefCheck {
                x: 102.5; y: 22
                gap: 5
                labelOffset: 0
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                text: "Show Waterfall Sample"
                checked: Prefs.waterfallSample
                onToggled: Prefs.waterfallSample = !Prefs.waterfallSample
            }
            PrefCheck {
                x: 102.5; y: 48.5
                gap: 5
                labelOffset: 0
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                text: "Resolve duplicates by moving files to the Trash when possible"
                checked: Prefs.trashDuplicates
                onToggled: Prefs.trashDuplicates = !Prefs.trashDuplicates
            }

            Rectangle { x: 22; y: 74.5; width: 556; height: 1; color: settings.ruleColor }

            Name { text: "Reset all dialog warnings:"; mid: 97.5 }
            Rectangle {
                id: resetWarnBtn
                x: 322.5; y: 85.5
                width: 119; height: 24
                radius: 6
                property bool done: false
                color: resetTap.pressed ? (settings.dark ? "#474645" : "#dcdcdc") : settings.btnFill
                Text {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: -0.5
                    anchors.verticalCenterOffset: 0.5
                    text: resetWarnBtn.done ? "Warnings Reset" : "Reset Warnings"
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13)
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: resetTap
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        resetWarnBtn.done = true;
                        resetWarnTimer.restart();
                    }
                }
                Timer { id: resetWarnTimer; interval: 2000; onTriggered: resetWarnBtn.done = false }
            }

            Name { text: "Maximum search results:"; mid: 126.5 }
            Rectangle {
                id: maxBox
                x: 322; y: 114.5
                width: 25.5; height: 23
                radius: 6
                color: settings.dark ? "#191919" : "#ffffff"
                border.width: 1
                border.color: (maxInput.activeFocus || settings.forceFocus) ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (settings.dark ? "#9a9a9a" : "#444444") : (settings.dark ? "#3a3938" : "#dedede"))
                Rectangle {
                    visible: maxInput.activeFocus || settings.forceFocus
                    anchors.fill: parent
                    anchors.margins: -2.5
                    radius: maxBox.radius + 2.5
                    color: "transparent"
                    border.width: 3.5
                    border.color: Theme.accentName === "blue" ? (settings.dark ? "#276d9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, settings.dark ? 0.48 : 0.42)
                }
                Rectangle {
                    visible: settings.forceFocus && !maxInput.activeFocus && maxInput.text.length > 0
                    anchors.centerIn: maxInput
                    width: Math.min(maxInput.width, maxInput.contentWidth + 2)
                    height: 16
                    color: settings.dark ? "#3f638b" : "#b3d7ff"
                }
                TextInput {
                    id: maxInput
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 4
                    topPadding: 0.5
                    clip: true
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    text: String(Prefs.maxSearchResults)
                    validator: IntValidator { bottom: 1; top: 999 }
                    onEditingFinished: {
                        const n = parseInt(text, 10);
                        if (!isNaN(n) && n > 0)
                            Prefs.maxSearchResults = n;
                    }
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13)
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    color: settings.colors.label.primary
                    selectionColor: settings.dark ? "#3f638b" : "#b3d7ff"
                    selectedTextColor: settings.colors.label.primary
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; maxMenu.open(); }
                    }
                    Platform.Menu {
                        id: maxMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: "Undo"; enabled: maxInput.canUndo; onTriggered: maxInput.undo() }
                        Platform.MenuItem { text: "Redo"; enabled: maxInput.canRedo; onTriggered: maxInput.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: "Cut"; enabled: maxInput.selectedText.length > 0; onTriggered: maxInput.cut() }
                        Platform.MenuItem { text: "Copy"; enabled: maxInput.selectedText.length > 0; onTriggered: maxInput.copy() }
                        Platform.MenuItem { text: "Paste"; enabled: maxInput.canPaste; onTriggered: maxInput.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: "Select All"; enabled: maxInput.text.length > 0; onTriggered: maxInput.selectAll() }
                    }
                }
            }
        }
    }

    Component {
        id: sidebar
        Item {
            implicitHeight: 110
            PrefCheck {
                x: 102.5; y: 24
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                text: "Show Languages in sidebar"
                checked: Prefs.showLanguages
                onToggled: Prefs.showLanguages = !Prefs.showLanguages
            }
            PrefCheck {
                x: 102.5; y: 50
                dark: settings.dark
                offFill: settings.checkOff
                front: settings.looksActive
                text: "Show Smart Collections"
                checked: Prefs.showSmartCollections
                onToggled: Prefs.showSmartCollections = !Prefs.showSmartCollections
            }
        }
    }

    Component {
        id: installation
        Item {
            implicitHeight: 110
            Name { text: "Default Install Location:"; mid: 40; rightEdge: 260 }
            PrefPopup {
                x: 270; y: 28; width: 200
                dark: settings.dark
                color: settings.btnFill
                items: [{ text: "Current User", value: "user" }, { text: "All Users", value: "system" }]
                current: Prefs.installLocation
                onChosen: (value) => Prefs.installLocation = value
            }
        }
    }

    Component {
        id: advanced
        Item {
            implicitHeight: 110
            Name { text: "Reset Standard Fonts:"; mid: 42; rightEdge: 260 }
            Rectangle {
                id: resetFontsBtn
                x: 270; y: 30; width: 118; height: 24; radius: 6
                property bool done: false
                color: resetFontsMa.pressed ? (settings.dark ? "#474645" : "#dcdcdc") : settings.btnFill
                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: resetFontsBtn.done ? "Fonts Refreshed" : "Reset Fonts…"
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont; font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13)
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: resetFontsMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Library.refresh();
                        resetFontsBtn.done = true;
                        resetFontsTimer.restart();
                    }
                }
                Timer { id: resetFontsTimer; interval: 2200; onTriggered: resetFontsBtn.done = false }
            }
        }
    }
}
