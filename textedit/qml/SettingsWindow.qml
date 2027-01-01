import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import TextEditor

// TextEdit's Settings, from the TextEdit menu or ⌘,: laid out as macOS
// 27's: 439 wide, a box 22 in from each side from 65 down with the two
// tabs' control astride its top edge, the headings in bold with their
// rows under them, and Restore All Defaults under the box. The first
// tab was measured from the window itself (Dark, 2026-11-28); where
// each row stands on both is the frames in TextEdit's own Preferences
// nib (read without opening it, 2026-12-10), which the measured rows
// agree with to half a point, and from it the type's size: what is in
// the box is small controls, 11, the tabs and the button under it 13.
// Only what our TextEdit does is here (a Mac's Options has grammar,
// automatic correction, links, data detectors and text replacement
// too), so the box ends sooner; both tabs share the taller one's
// height, as a Mac's share theirs. Each control sets Prefs, which every
// window reads live. A plain window in the session's frame; y's below
// are the Mac's less its 32 bar.
Window {
    id: settings
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    readonly property Appearance appearance: Appearance {}
    readonly property real bar: 0
    readonly property bool dark: App.dark
    readonly property bool looksActive: active || App.active
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    readonly property color ink: colors.label.primary
    // Neutral Dark base subtly tinted from Theme.wallpaperColor when Theme.wallpaperTint is on.
    readonly property color ground: dark ? Theme.tintGround("#242323", 0.018, dark) : "#ffffff"
    readonly property color boxFill: dark ? Theme.tintGround("#2d2d2c", 0.018, dark) : "#f8f8f8"
    readonly property color boxEdge: dark ? "#4a4948" : "#efefef"
    readonly property color face: dark ? "#403f3e" : "#e7e7e7"
    readonly property color restoreFace: dark ? "#383737" : "#efefef"
    readonly property color fieldFill: dark ? "#1a1919" : "#fefefe"
    readonly property color fieldEdge: dark ? "#3a3938" : "#e7e7e7"
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#2b6f9e" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    property bool forceFocus: false
    property int tab: 0

    title: qsTr("Settings")
    flags: Qt.Window | Qt.FramelessWindowHint
    readonly property real tall: 676
    width: 439
    height: tall
    minimumWidth: 439
    maximumWidth: 439
    minimumHeight: tall
    maximumHeight: tall
    color: "transparent"

    // Text on a line whose middle is at the Mac's y.
    component Line: Text {
        property real mid
        y: mid - settings.bar - height / 2
        horizontalAlignment: Text.AlignLeft
        color: settings.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: Theme.axesFor(11, settings.dark)
        renderType: Text.NativeRendering
    }
    component Heading: Line {
        anchors.left: parent.left
        anchors.leftMargin: 43
        font.weight: Font.Bold
    }
    component Check: PrefCheck {
        property real mid
        anchors.left: parent.left
        anchors.leftMargin: 43
        y: mid - settings.bar - 7
        box: 14
        size: 11
        dark: settings.dark
        offFill: settings.dark ? "#484644" : "#e3e3e3"
        front: settings.looksActive
        // (Its words end inside the box: any too long stand a little closer.)
        room: 409 - anchors.leftMargin - 14 - 4
    }
    // One of a set: a ring, filled in the accent color with a white dot
    // when it is the choice (gray in a window that isn't in front).
    component Radio: Item {
        id: radio
        property real mid
        property bool chosen
        property string text
        signal picked()
        anchors.left: parent.left
        anchors.leftMargin: 43
        y: mid - settings.bar - 7
        width: 14 + 4 + label.implicitWidth
        height: 14
        Accessible.role: Accessible.RadioButton
        Accessible.name: text
        Accessible.checked: chosen
        Rectangle {
            id: ring
            anchors.left: parent.left
            width: 14
            height: 14
            radius: 7
            color: radio.chosen && settings.looksActive
                 ? (Theme.accentName === "blue" ? (settings.dark ? "#127eff" : "#0078fa") : Theme.accent.bg)
                 : radio.chosen ? (settings.dark ? "#545250" : "#d8d8d8")
                 : settings.dark ? "#474443" : "#e4e4e4"
            Rectangle {
                anchors.centerIn: parent
                visible: radio.chosen
                width: 5
                height: 5
                radius: 2.5
                color: settings.looksActive ? Theme.accent.fg : settings.dark ? "#e1e1e1" : "#ffffff"
            }
        }
        Text {
            id: label
            anchors.left: ring.right
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            horizontalAlignment: Text.AlignLeft
            text: radio.text
            color: settings.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, settings.dark)
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: radio.picked() }
    }
    // A whole number in a dark field; Return, Tab or a click elsewhere
    // takes it, within its limits.
    component NumberField: Rectangle {
        id: field
        property real mid
        property int value
        property int least: 1
        property int most: 999
        property bool forcedFocus: false
        signal took(int value)
        anchors.left: parent.left
        anchors.leftMargin: 89
        y: mid - settings.bar - 11.5
        width: 40
        height: 23
        radius: 6
        color: settings.fieldFill
        border.width: 1
        border.color: (input.activeFocus || field.forcedFocus) ? "transparent" : ((Theme.increaseContrast || Theme.showBorders) ? (settings.dark ? "#9a9a9a" : "#444444") : settings.fieldEdge)
        Rectangle {
            visible: input.activeFocus || field.forcedFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: 8.5
            color: "transparent"
            border.width: 3.5
            border.color: settings.focusRing
        }
        Rectangle {
            visible: field.forcedFocus && !input.activeFocus && input.text.length > 0
            x: input.leftPadding - 1
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(input.width - input.leftPadding - input.rightPadding + 2, input.contentWidth + 2)
            height: 14
            color: Theme.accentName === "blue" ? (settings.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
        }
        TextInput {
            id: input
            anchors.fill: parent
            leftPadding: 7
            rightPadding: 7
            topPadding: 1
            verticalAlignment: TextInput.AlignVCenter
            text: field.value
            color: (input.activeFocus || field.forcedFocus) ? (settings.dark ? "#ffffff" : "#000000") : settings.ink
            selectionColor: Theme.accentName === "blue" ? (settings.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: settings.dark ? "#ffffff" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, settings.dark)
            renderType: Text.NativeRendering
            selectByMouse: true
            validator: IntValidator { bottom: 0; top: 9999 }
            activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Number value")
            onActiveFocusChanged: if (activeFocus) selectAll()
            onEditingFinished: {
                const typed = parseInt(text, 10);
                const next = isNaN(typed) ? field.value : Math.max(field.least, Math.min(field.most, typed));
                text = Qt.binding(() => field.value);
                if (next !== field.value)
                    field.took(next);
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; numMenu.open(); }
            }
            Platform.Menu {
                id: numMenu
                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Undo"); enabled: input.canUndo; onTriggered: input.undo() }
                Platform.MenuItem { text: qsTr("Redo"); enabled: input.canRedo; onTriggered: input.redo() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: input.selectedText.length > 0; onTriggered: input.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: input.selectedText.length > 0; onTriggered: input.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: input.canPaste; onTriggered: input.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: input.text.length > 0; onTriggered: input.selectAll() }
            }
        }
    }
    // Words in a dark field (a new document's properties); Return, Tab or
    // a click elsewhere takes them.
    component WordField: Rectangle {
        id: words
        property real mid
        property string value
        signal took(string value)
        anchors.left: parent.left
        anchors.leftMargin: 120.5
        y: mid - settings.bar - 12
        width: 276.5
        height: 24
        radius: 6
        color: settings.fieldFill
        border.width: 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (settings.dark ? "#9a9a9a" : "#444444") : settings.fieldEdge
        Rectangle {
            visible: typed.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: 8.5
            color: "transparent"
            border.width: 3.5
            border.color: settings.focusRing
        }
        TextInput {
            id: typed
            anchors.fill: parent
            leftPadding: 5
            rightPadding: 5
            horizontalAlignment: TextInput.AlignLeft
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            text: words.value
            color: settings.ink
            selectionColor: Theme.accentName === "blue" ? (settings.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: settings.dark ? "#ffffff" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, settings.dark)
            renderType: Text.NativeRendering
            selectByMouse: true
            activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Document property")
            onEditingFinished: {
                const next = text.trim();
                text = Qt.binding(() => words.value);
                if (next !== words.value)
                    words.took(next);
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; wordMenu.open(); }
            }
            Platform.Menu {
                id: wordMenu
                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Undo"); enabled: typed.canUndo; onTriggered: typed.undo() }
                Platform.MenuItem { text: qsTr("Redo"); enabled: typed.canRedo; onTriggered: typed.redo() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: typed.selectedText.length > 0; onTriggered: typed.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: typed.selectedText.length > 0; onTriggered: typed.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: typed.canPaste; onTriggered: typed.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: typed.text.length > 0; onTriggered: typed.selectAll() }
            }
        }
    }
    // (`big`: the one under the box, a regular control; those in it are small.)
    component Push: Rectangle {
        id: push
        property string text
        property bool big: false
        signal clicked()
        width: Math.ceil(pushLabel.implicitWidth) + (big ? 24 : 20)
        height: big ? 24 : 20
        radius: big ? 6 : 5
        readonly property color baseColor: big ? settings.restoreFace : settings.face
        color: pushTap.pressed ? Qt.tint(baseColor, settings.dark ? "#18ffffff" : "#18000000") : baseColor
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: settings.dark ? "#9a9a9a" : "#444444"
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Button
        Accessible.name: text
        Keys.onSpacePressed: if (enabled) push.clicked()
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) push.clicked(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (enabled) push.clicked(); }
        Rectangle {
            visible: push.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: push.radius + 2.5
            color: "transparent"
            border.width: 2.5
            border.color: settings.focusRing
        }
        Text {
            id: pushLabel
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: push.big ? -1 : 0
            anchors.verticalCenterOffset: 0.5
            text: push.text
            color: settings.ink
            font.family: Theme.uiFont
            font.pixelSize: push.big ? 13 : 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(push.big ? 13 : 11, text)
            font.variableAxes: Theme.axesFor(push.big ? 13 : 11, settings.dark)
            renderType: Text.NativeRendering
        }
        MouseArea { id: pushTap; anchors.fill: parent; onClicked: push.clicked() }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 16
        color: settings.ground
        clip: true

        PanelBar {
            panel: settings
            title: qsTr("Settings")
            dark: settings.dark
            standard: true
            forceActive: settings.looksActive
            band: settings.dark ? Theme.tintGround("#2d2d2c", 0.020, settings.dark) : "#ffffff"
            line: settings.dark ? "#383636" : "#e8e8e8"
            topLeftRadius: 16
            topRightRadius: 16
        }

    // The box, 64 to 627 down in macOS 26's 439×676 Settings window.
    Rectangle {
        x: 20
        y: 64 - settings.bar
        width: settings.width - 40
        height: 563
        radius: 6
        color: settings.boxFill
        border.width: 0.5
        border.color: settings.boxEdge
    }
    // The tabs, astride the box's top edge.
    Rectangle {
        id: tabs
        readonly property var names: [qsTr("New Document"), qsTr("Open and Save")]
        x: 99
        y: 52.5 - settings.bar
        width: 241.5
        height: 24
        radius: 7
        color: settings.dark ? "#3a3837" : "#efefef"
        Repeater {
            model: tabs.names
            Item {
                id: segTab
                required property string modelData
                required property int index
                readonly property bool on: settings.tab === index
                anchors.left: parent.left
                anchors.leftMargin: index * tabs.width / 2 + 1.5
                y: 1.5
                width: tabs.width / 2 - 3
                height: tabs.height - 3

                Rectangle {
                    id: segShadowSrc
                    visible: false
                    anchors.fill: parent
                    radius: 5.5
                    color: "#ffffff"
                }
                MultiEffect {
                    visible: segTab.on && !settings.dark
                    anchors.fill: parent
                    source: segShadowSrc
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, 0.14)
                    shadowBlur: 0.22
                    shadowVerticalOffset: 1.0
                    shadowHorizontalOffset: 0
                    paddingRect: Qt.rect(3, 2, 3, 4)
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 5.5
                    color: !segTab.on ? "transparent" : settings.dark ? "#585755" : "#f7f7f7"
                    border.width: segTab.on ? 0.5 : 0
                    border.color: settings.dark ? "#858382" : "#d0d0d0"
                    Text {
                        anchors.centerIn: parent
                        text: segTab.modelData
                        color: settings.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(13, text)
                        font.variableAxes: Theme.axesFor(13, settings.dark)
                        renderType: Text.NativeRendering
                    }
                }
                MouseArea { anchors.fill: parent; onClicked: settings.tab = segTab.index }
            }
        }
    }

    Item {
        id: fontRows
        anchors.fill: parent
        visible: settings.tab === 0
        readonly property real buttonX: Math.max(127, 43 + Math.ceil(Math.max(plainLabel.implicitWidth, richLabel.implicitWidth)) + 7)

        Heading { mid: 93; text: qsTr("Format") }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 112; width: 352; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 9; text: qsTr("Use the Format menu to choose settings for an open document.") }
        Radio { mid: 131; text: qsTr("Rich text"); chosen: Prefs.rich; onPicked: Prefs.rich = true }
        // Beside the two (its box 7 right of its frame in the nib, as the others' are of theirs).
        Check { anchors.leftMargin: 210; mid: 131; text: qsTr("Wrap to page"); checked: Prefs.wrapToPage; onToggled: Prefs.wrapToPage = !checked }
        Radio { mid: 149; text: qsTr("Plain text"); chosen: !Prefs.rich; onPicked: Prefs.rich = false }

        Heading { mid: 175; text: qsTr("Window Size") }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 198; text: qsTr("Width:") }
        NumberField { mid: 198; value: Prefs.columns; least: 20; most: 400; forcedFocus: settings.forceFocus; onTook: (value) => Prefs.columns = value }
        Line { anchors.left: parent.left; anchors.leftMargin: 137; mid: 198; text: qsTr("characters") }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 226; text: qsTr("Height:") }
        NumberField { mid: 226; value: Prefs.lines; least: 5; most: 200; onTook: (value) => Prefs.lines = value }
        Line { anchors.left: parent.left; anchors.leftMargin: 137; mid: 226; text: qsTr("lines") }

        Heading { mid: 253; text: qsTr("Font") }
        // The two buttons start where the longer label ends (127 on a Mac).
        Line { id: plainLabel; anchors.left: parent.left; anchors.leftMargin: 43; mid: 275; text: qsTr("Plain text font:") }
        Push { id: plainChange; anchors.left: parent.left; anchors.leftMargin: fontRows.buttonX; y: 275 - settings.bar - 10; width: 70; text: qsTr("Change…"); onClicked: fonts.choose(true, Prefs.plainFont, Prefs.plainSize) }
        Line { anchors.left: parent.left; anchors.leftMargin: fontRows.buttonX + plainChange.width + 10; mid: 275; text: Prefs.plainFont + " " + Prefs.plainSize }
        Line { id: richLabel; anchors.left: parent.left; anchors.leftMargin: 43; mid: 299; text: qsTr("Rich text font:") }
        Push { anchors.left: parent.left; anchors.leftMargin: fontRows.buttonX; y: 299 - settings.bar - 10; width: 70; text: qsTr("Change…"); onClicked: fonts.choose(false, Prefs.richFamily, Prefs.richSize) }
        Line { anchors.left: parent.left; anchors.leftMargin: fontRows.buttonX + plainChange.width + 10; mid: 299; text: Prefs.richFamily + " " + Prefs.richSize }

        // What a new document's properties start as (File ▸ Show
        // Properties has them, with the rest).
        Heading { mid: 323; text: qsTr("Properties") }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 43
            y: 333.5 - settings.bar
            width: 342
            height: 42
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            fontSizeMode: Text.VerticalFit
            minimumPixelSize: 9
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: qsTr("Document properties are saved only with rich text files. Choose File > Show Properties to change the properties for an open document.")
            color: settings.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, settings.dark)
            renderType: Text.NativeRendering
        }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 390; text: qsTr("Author:") }
        WordField { mid: 390; value: Prefs.author; onTook: (value) => Prefs.author = value }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 415; text: qsTr("Organization:") }
        WordField { mid: 415; value: Prefs.company; onTook: (value) => Prefs.company = value }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 440; text: qsTr("Copyright:") }
        WordField { mid: 440; value: Prefs.copyright; onTook: (value) => Prefs.copyright = value }

        // All 12 macOS 26 Options checkboxes (7 rows from 488, 20 pt pitch,
        // left column x = 43, right column x = 286).
        Heading { mid: 466; text: qsTr("Options") }
        Check { mid: 488; text: qsTr("Check spelling as you type"); checked: Prefs.spelling; onToggled: Prefs.spelling = !checked }
        Check { mid: 508; text: qsTr("Check grammar with spelling"); checked: Prefs.grammar; onToggled: Prefs.grammar = !checked }
        Check { mid: 528; text: qsTr("Correct spelling automatically"); checked: Prefs.autoCorrect; onToggled: Prefs.autoCorrect = !checked }
        Check { mid: 548; text: qsTr("Show ruler"); checked: Prefs.ruler; onToggled: Prefs.ruler = !checked }
        Check { mid: 568; text: qsTr("Data detectors"); checked: Prefs.dataDetectors; onToggled: Prefs.dataDetectors = !checked }
        Check { mid: 588; text: qsTr("Smart quotes and dashes in rich text documents only"); checked: Prefs.smartRichOnly; onToggled: Prefs.smartRichOnly = !checked }
        Check { mid: 608; text: qsTr("Check and correct spelling in rich text documents only"); checked: Prefs.spellRichOnly; onToggled: Prefs.spellRichOnly = !checked }
        Check { anchors.leftMargin: 286; mid: 488; text: qsTr("Smart copy/paste"); checked: Prefs.smartCopyPaste; onToggled: Prefs.smartCopyPaste = !checked }
        Check { anchors.leftMargin: 286; mid: 508; text: qsTr("Smart quotes"); checked: Prefs.smartQuotes; onToggled: Prefs.smartQuotes = !checked }
        Check { anchors.leftMargin: 286; mid: 528; text: qsTr("Smart dashes"); checked: Prefs.smartDashes; onToggled: Prefs.smartDashes = !checked }
        Check { anchors.leftMargin: 286; mid: 548; text: qsTr("Smart links"); checked: Prefs.smartLinks; onToggled: Prefs.smartLinks = !checked }
        Check { anchors.leftMargin: 286; mid: 568; text: qsTr("Text replacement"); checked: Prefs.textReplacement; onToggled: Prefs.textReplacement = !checked }
    }

    Item {
        id: encodingRows
        anchors.fill: parent
        visible: settings.tab === 1
        // The pop-ups in one column, clear of the longest name before them
        // (at 135 in the nib, 268 wide: to 403).
        readonly property real popX: Math.max(135, 43 + Math.ceil(Math.max(openingLabel.implicitWidth, savingLabel.implicitWidth, typeLabel.implicitWidth)) + 6)
        readonly property var encodings: [
            { text: qsTr("Automatic"), value: "auto" },
            {},
            { text: qsTr("Unicode (UTF-8)"), value: "utf-8" },
            { text: qsTr("Unicode (UTF-16)"), value: "utf-16" },
            { text: qsTr("Western (ISO Latin 1)"), value: "latin1" },
            {},
            { text: qsTr("Customize Encodings List…"), value: "customize:" },
        ]
        component Pop: PrefPopup {
            property real mid
            anchors.left: parent.left
            anchors.leftMargin: encodingRows.popX
            y: mid - settings.bar - 10
            width: 403 - encodingRows.popX
            small: true
            dark: settings.dark
            color: settings.face
        }

        Heading { mid: 93; text: qsTr("When Opening a File:") }
        Check { mid: 115; text: qsTr("Display HTML files as HTML code instead of formatted text"); checked: Prefs.htmlAsCode; onToggled: Prefs.htmlAsCode = !checked }
        Check { mid: 136; text: qsTr("Display RTF files as RTF code instead of formatted text"); checked: Prefs.rtfAsCode; onToggled: Prefs.rtfAsCode = !checked }

        Heading { mid: 169; text: qsTr("When Saving a File:") }
        Check { mid: 191; text: qsTr("Add “.txt” extension to plain text files"); checked: Prefs.addTxt; onToggled: Prefs.addTxt = !checked }

        Heading { mid: 223; text: qsTr("Plain Text File Encoding") }
        Line { id: openingLabel; anchors.left: parent.left; anchors.leftMargin: 43; mid: 248; text: qsTr("Opening files:") }
        Pop {
            mid: 248
            items: parent.encodings
            current: Prefs.openEncoding
            onChosen: (value) => value === "customize:" ? encodingsPanel.show() : (Prefs.openEncoding = value)
        }
        Line { id: savingLabel; anchors.left: parent.left; anchors.leftMargin: 43; mid: 276; text: qsTr("Saving files:") }
        Pop {
            mid: 276
            items: parent.encodings
            current: Prefs.saveEncoding
            onChosen: (value) => value === "customize:" ? encodingsPanel.show() : (Prefs.saveEncoding = value)
        }

        // How a web page is written (html.mjs's options).
        Heading { mid: 310; text: qsTr("HTML Saving Options") }
        Line { id: typeLabel; anchors.left: parent.left; anchors.leftMargin: 43; mid: 333; text: qsTr("Document type:") }
        Pop {
            mid: 333
            items: [{ text: "HTML 4.01 Strict", value: "strict" }, { text: "HTML 4.01 Transitional", value: "transitional" },
                    { text: "XHTML 1.0 Strict", value: "xstrict" }, { text: "XHTML 1.0 Transitional", value: "xtransitional" }]
            current: Prefs.htmlType
            onChosen: (value) => Prefs.htmlType = value
        }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 361; text: qsTr("Styling:") }
        Pop {
            mid: 361
            items: [{ text: qsTr("Embedded CSS"), value: "embedded" }, { text: qsTr("Inline CSS"), value: "inline" }, { text: qsTr("No CSS"), value: "none" }]
            current: Prefs.htmlStyling
            onChosen: (value) => Prefs.htmlStyling = value
        }
        Line { anchors.left: parent.left; anchors.leftMargin: 43; mid: 389; text: qsTr("Encoding:") }
        Pop {
            mid: 389
            items: [{ text: qsTr("Unicode (UTF-8)"), value: "utf-8" }, { text: qsTr("Unicode (UTF-16)"), value: "utf-16" }, { text: qsTr("Western (ISO Latin 1)"), value: "latin1" }]
            current: Prefs.htmlEncoding
            onChosen: (value) => Prefs.htmlEncoding = value
        }
        Check { mid: 414; text: qsTr("Preserve white space"); checked: Prefs.htmlPreserve; onToggled: Prefs.htmlPreserve = !checked }
    }

    EncodingsPanel {
        id: encodingsPanel
        visible: false
    }

    Push {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 637 - settings.bar
        width: 143
        big: true
        text: qsTr("Restore All Defaults")
        onClicked: Prefs.restore()
    }
    }

    // Change…: the Fonts panel (the kit's), on the font in use by the
    // family that stands in for it here (Helvetica is a name the system
    // answers to, not a font in its list). Each choice is kept at once.
    QtObject {
        id: fonts
        function choose(plain, family, size) {
            Fonts.show(App, { family: App.family(family), weight: 400, italic: false, size: size }, (chosen, weight, italic, points) => {
                if (plain) {
                    Prefs.plainFamily = chosen;
                    Prefs.plainSize = Math.round(points);
                } else {
                    Prefs.richFamily = chosen;
                    Prefs.richSize = Math.round(points);
                }
            }, settings);
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: settings.close() }
}
