import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Qt.labs.platform as Platform
import Ambrosia

// A pop-up button in a Settings window (PreferencesWindow.qml), measured
// from macOS 27's Finder Settings: 24 tall on a rounded fill, the current
// choice 14 in and the up-down chevron at its right end. A click opens
// its menu with the current choice over the button, checked. The menu is
// the platform's (the session's widget style draws it as a Mac's), so it
// reaches past the edges of a small window. It says what was chosen;
// whoever owns the setting sets `current`.
Rectangle {
    id: button

    // [{ text, value }]; an item without a value is a separator.
    property var items: []
    property var current
    // A small control: 20 tall, its words at 11.
    property bool small: false
    property real textInset: small ? 10 : 12
    signal chosen(var value)

    property bool dark: Theme.dark
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    // Accept both plain JS Arrays and Qt QVariantList sequences (which have
    // numeric .length and indexed access, though Array.isArray() returns false).
    readonly property int itemCount: (items && typeof items !== "string" && typeof items.length === "number") ? items.length : 0
    readonly property int currentIndex: {
        for (let i = 0; i < itemCount; ++i) {
            const item = items[i];
            if (item && item.value === current)
                return i;
        }
        return -1;
    }
    readonly property string text: currentIndex >= 0 && currentIndex < itemCount && items[currentIndex] ? (items[currentIndex].text ?? "") : ""

    implicitWidth: label.implicitWidth + 48
    height: small ? 20 : 24
    radius: small ? 5 : 6
    color: dark ? "#3b3937" : "#efefef"
    border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
    border.color: Theme.increaseContrast ? (dark ? "#8e8c8a" : "#636366") : (dark ? "#5a5856" : "#b8b8bc")
    activeFocusOnTab: true
    Accessible.role: Accessible.ComboBox
    Accessible.name: text
    Keys.onSpacePressed: open()
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } open(); }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } open(); }
    Keys.onDownPressed: open()
    Keys.onUpPressed: open()

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: button.radius + 3
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (button.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, button.dark ? 0.55 : 0.42)
    }

    // Open under the button, not over it: for a list that may be long. A
    // menu can't reach above its window's top on Wayland (a window doesn't
    // know where it is on the screen), so with the current row far down
    // the list it would come up scrolled.
    property bool below: false

    function open() {
        if (!button.enabled || itemCount === 0)
            return;
        if (below)
            menu.open(under);
        else
            menu.open(over, entries.objectAt(Math.max(0, currentIndex)));
    }
    Item {
        id: under
        y: button.height + 3
        width: 1
        height: 1
    }
    // Where the menu's current row goes: its top left at this one's bottom
    // left, which puts the row's text over the button's (the menu's rows
    // are 22 tall, their text 40 in).
    Item {
        id: over
        x: -26
        y: -5
        width: 1
        height: 1
    }

    Text {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: button.textInset
        anchors.right: parent.right
        anchors.rightMargin: 26
        horizontalAlignment: Text.AlignLeft
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        elide: Text.ElideRight
        text: button.text
        color: button.colors.label.primary
        opacity: button.enabled ? 1 : (button.dark ? 0.30 : 0.27)
        font.family: Theme.uiFont
        font.pixelSize: button.small ? 11 : 13
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(button.small ? 11 : 13, text)
        font.variableAxes: Theme.axesFor(button.small ? 11 : 13, button.dark)
        renderType: Text.NativeRendering
    }
    Shape {
        anchors.right: parent.right
        anchors.rightMargin: button.small ? 6.5 : 8
        y: (button.height - (button.small ? 11 : 12)) / 2
        width: button.small ? 10 : 12
        height: button.small ? 11 : 12
        opacity: button.enabled ? 1 : (button.dark ? 0.30 : 0.27)
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: button.colors.label.primary
            strokeWidth: button.small ? 1.35 : 1.55
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: button.small ? "M2.5 4.2L5.0 1.8l2.5 2.4M2.5 6.8L5.0 9.2l2.5-2.4" : "M3.2 4.5L6 1.7l2.8 2.8M3.2 7.5L6 10.3l2.8-2.8" }
        }
    }
    TapHandler { onTapped: button.open() }

    Platform.Menu {
        id: menu
        onAboutToShow: { const w = button.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
        onAboutToHide: { const w = button.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }

        Instantiator {
            id: entries
            model: button.items
            delegate: Platform.MenuItem {
                required property var modelData
                separator: modelData.value === undefined
                text: String(modelData.text ?? "").replace(/&/g, "&&")
                checkable: !separator
                checked: !separator && modelData.value === button.current
                onTriggered: button.chosen(modelData.value)
            }
            onObjectAdded: (index, object) => menu.insertItem(index, object)
            onObjectRemoved: (index, object) => menu.removeItem(object)
        }
    }
}
