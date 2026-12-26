import QtQuick
import Ambrosia
import Settings

// The toolbar over the content: back and forward in a glass capsule, then
// the pane's name (not while the page's header box shows it). Positions are
// the window's.
Item {
    id: toolbar

    required property var settings
    property bool showsTitle: true

    height: Look.toolbar

    TapHandler {
        enabled: !toolbar.settings.underSheet
        onDoubleTapped: {
            const cmd = Windowing.titleBarDoubleClick;
            if (cmd === "Nothing") return;
            if (cmd === "Minimize") toolbar.settings.showMinimized();
            else App.zoom(toolbar.settings);
        }
    }

    Capsule {
        id: nav
        x: Look.navX
        y: Look.navY
        width: Look.navWidth

        Repeater {
            model: [
                { glyph: "back", name: "Back", enabled: toolbar.settings.canGoBack, act: () => toolbar.settings.back() },
                { glyph: "forward", name: "Forward", enabled: toolbar.settings.canGoForward, act: () => toolbar.settings.forward() },
            ]
            Item {
                id: button
                required property var modelData
                required property int index
                width: Look.control
                height: Look.control
                activeFocusOnTab: modelData.enabled
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name
                Keys.onSpacePressed: (event) => { if (button.modelData.enabled) { button.modelData.act(); event.accepted = true; } }
                Keys.onReturnPressed: (event) => { if (button.modelData.enabled) { button.modelData.act(); event.accepted = true; } }
                Keys.onEnterPressed: (event) => { if (button.modelData.enabled) { button.modelData.act(); event.accepted = true; } }

                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 28
                    radius: height / 2
                    color: Theme.color.fill.tertiary
                    visible: tap.pressed && button.modelData.enabled
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 28
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: button.activeFocus && button.modelData.enabled
                }
                Glyph {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: button.index === 0 ? 0 : 1
                    name: button.modelData.glyph
                    size: 19.5
                    color: button.modelData.enabled ? Theme.color.label.primary : Theme.color.label.tertiary
                }
                TapHandler {
                    id: tap
                    enabled: button.modelData.enabled
                    onTapped: button.modelData.act()
                }
            }
        }
    }
    // Between the two halves.
    Rectangle {
        x: nav.x + Look.control
        y: nav.y + (Look.control - height) / 2
        width: 1
        height: 20
        color: Look.capsuleDivider
    }

    Label {
        x: Look.titleX
        y: -0.5
        width: parent.width - x - 12
        height: Look.toolbar
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: toolbar.settings.title
        style: Theme.text.title3
        color: toolbar.settings.looksActive ? Theme.color.label.primary : Theme.color.label.tertiary
        opacity: toolbar.showsTitle ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
    }
}
