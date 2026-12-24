import QtQuick
import QtQuick.Window
import Ambrosia

// Floating macOS "Substitutions" utility window, wrapping the pixel-matched
// kit/SubstitutionsPanel (359×126) under a 24 pt AppKit utility title bar.
// Shared by TextEdit and Notes.
Window {
    id: win

    required property var owner
    property bool smartDashes: true
    property bool smartLinks: false
    property bool textReplacement: true
    property bool smartQuotes: true
    property string doubleQuoteStyle: "\u201cabc\u201d"
    property string singleQuoteStyle: "\u2018abc\u2019"
    property bool dark: Theme.dark
    property bool forceActive: false

    signal smartDashesToggled(bool value)
    signal smartLinksToggled(bool value)
    signal textReplacementToggled(bool value)
    signal smartQuotesToggled(bool value)
    signal doubleQuoteStyleSelected(string value)
    signal singleQuoteStyleSelected(string value)
    signal replaceAllRequested()
    signal replaceInSelectionRequested()
    signal textSettingsRequested()

    readonly property int titleBar: 24
    readonly property bool looksActive: active || forceActive

    title: "Substitutions"
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 359
    height: 126 + titleBar
    minimumWidth: 359
    maximumWidth: 359
    minimumHeight: 126 + titleBar
    maximumHeight: 126 + titleBar
    color: "transparent"

    property bool syncing: false

    function syncFromHost() {
        syncing = true;
        panel.smartDashes = win.smartDashes;
        panel.smartLinks = win.smartLinks;
        panel.textReplacement = win.textReplacement;
        panel.smartQuotes = win.smartQuotes;
        panel.doubleQuoteStyle = win.doubleQuoteStyle;
        panel.singleQuoteStyle = win.singleQuoteStyle;
        syncing = false;
    }

    onSmartDashesChanged: if (!syncing) { syncing = true; panel.smartDashes = smartDashes; syncing = false; }
    onSmartLinksChanged: if (!syncing) { syncing = true; panel.smartLinks = smartLinks; syncing = false; }
    onTextReplacementChanged: if (!syncing) { syncing = true; panel.textReplacement = textReplacement; syncing = false; }
    onSmartQuotesChanged: if (!syncing) { syncing = true; panel.smartQuotes = smartQuotes; syncing = false; }
    onDoubleQuoteStyleChanged: if (!syncing) { syncing = true; panel.doubleQuoteStyle = doubleQuoteStyle; syncing = false; }
    onSingleQuoteStyleChanged: if (!syncing) { syncing = true; panel.singleQuoteStyle = singleQuoteStyle; syncing = false; }
    onVisibleChanged: if (visible) syncFromHost()
    Component.onCompleted: syncFromHost()

    Connections {
        target: win.owner
        function onVisibleChanged() {
            if (win.owner && !win.owner.visible)
                win.close();
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: win.close() }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: win.dark ? "#242222" : "#ffffff"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (win.dark ? "#9a9a9a" : "#444444") : (win.dark ? "#474646" : "#d8d8d8")
        clip: true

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
                x: 8
                y: 7
                spacing: 7
                HoverHandler { id: lightHover }

                Rectangle {
                    id: closeLight
                    width: 10; height: 10; radius: 5
                    readonly property bool lit: win.looksActive || lightHover.hovered
                    Accessible.role: Accessible.Button
                    Accessible.name: "Close"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: closeLight.lit ? (win.dark ? "#f8b8ae" : "#fbada7") : (win.dark ? "#767575" : "#d5d5d8") }
                        GradientStop { position: 0.5; color: closeLight.lit ? (win.dark ? "#ee5a50" : "#e0554d") : (win.dark ? "#4b4a4a" : "#c6c6ca") }
                        GradientStop { position: 1.0; color: closeLight.lit ? (win.dark ? "#f8c0b6" : "#f6b2b0") : (win.dark ? "#696868" : "#d2d2d5") }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: closeLight.lit ? (win.dark ? "#f8655a" : "#fe7066") : (win.dark ? "#545353" : "#ededf0") }
                            GradientStop { position: 0.5; color: closeLight.lit ? (win.dark ? "#f55247" : "#fa7970") : (win.dark ? "#4b4b4b" : "#e7e7ea") }
                            GradientStop { position: 1.0; color: closeLight.lit ? (win.dark ? "#ef675f" : "#f78f8a") : (win.dark ? "#484747" : "#eeeeef") }
                        }
                    }
                    Text {
                        visible: lightHover.hovered || (Theme.differentiateWithoutColor && closeLight.lit)
                        anchors.centerIn: parent
                        text: "×"
                        font.pixelSize: 8
                        font.weight: Font.Bold
                        color: "#4c0000"
                    }
                    TapHandler { onTapped: win.close() }
                }

                Repeater {
                    model: 2
                    Rectangle {
                        width: 10; height: 10; radius: 5
                        color: win.dark ? "#444343" : "#e4e4e7"
                        border.width: 0.5
                        border.color: win.dark ? "#585757" : "#d0d0d4"
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: win.title
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: win.looksActive ? (win.dark ? "#e8e8e8" : "#262626") : (win.dark ? "#8b8a8a" : "#8c8c8c")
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

        SubstitutionsPanel {
            id: panel
            y: win.titleBar
            dark: win.dark

            onSmartDashesChanged: if (!win.syncing) win.smartDashesToggled(smartDashes)
            onSmartLinksChanged: if (!win.syncing) win.smartLinksToggled(smartLinks)
            onTextReplacementChanged: if (!win.syncing) win.textReplacementToggled(textReplacement)
            onSmartQuotesChanged: if (!win.syncing) win.smartQuotesToggled(smartQuotes)
            onDoubleQuoteStyleChanged: if (!win.syncing) win.doubleQuoteStyleSelected(doubleQuoteStyle)
            onSingleQuoteStyleChanged: if (!win.syncing) win.singleQuoteStyleSelected(singleQuoteStyle)
            onReplaceAllClicked: win.replaceAllRequested()
            onReplaceInSelectionClicked: win.replaceInSelectionRequested()
            onTextSettingsClicked: win.textSettingsRequested()
        }
    }
}
