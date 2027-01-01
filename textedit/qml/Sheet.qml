import QtQuick
import QtQuick.Effects
import Ambrosia
import TextEditor

// One of AppKit's small sheets over a document window, pixel-matched to
// macOS 27.3 Golden Gate: the window dims a little and a card in its middle
// asks, small controls all. What goes on the card is written inside; Return
// is `accepted`, Escape `cancelled`, whichever of its fields has the keys.
Rectangle {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property real cardWidth: 300
    property real cardHeight: 200
    property real cardRadius: 16
    property color cardColor: dark ? "#242222" : "#ffffff"
    property bool cardBorder: true
    default property alias content: card.data
    signal accepted()
    signal cancelled()

    implicitWidth: cardWidth
    implicitHeight: cardHeight

    function show(first) {
        visible = true;
        (first ?? card).forceActiveFocus();
    }
    function hide() {
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    visible: matchNib
    radius: matchNib ? 0 : (window ? window.corner : 0)
    color: matchNib ? cardColor : (dark ? "#20000000" : "#2d000000")
    // Nothing under the card takes a click while it asks.
    MouseArea { visible: !sheet.matchNib; anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.cancelled()
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: sheet.cardWidth
        height: sheet.cardHeight
        radius: sheet.matchNib ? 0 : sheet.cardRadius
        color: sheet.cardColor
        border.width: !sheet.matchNib && (sheet.cardBorder || Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
        focus: true
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.accepted(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.accepted(); }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.cancelled(); }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                sheet.cancelled();
                event.accepted = true;
            }
        }
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        // (A click on the card itself leaves the keys with its field.)
        MouseArea { anchors.fill: parent; z: -1 }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
    }
}
