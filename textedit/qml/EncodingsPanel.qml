import QtQuick
import QtQuick.Window
import Ambrosia
import TextEditor

// Customize Encodings List panel, pixel-matched to macOS 27.3 Golden Gate
// TextEdit's SelectEncodingsPanel.nib (336×211 pt).
Window {
    id: panel
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property alias activeControls: content.activeControls
    property alias encodingsList: content.encodingsList

    function defaultEncodings() { return content.defaultEncodings(); }
    function setAll(state) { content.setAll(state); }
    function toggleAt(idx) { content.toggleAt(idx); }

    title: qsTr("Customize Encodings List")
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 336
    height: 211
    minimumWidth: 336
    maximumWidth: 336
    minimumHeight: 211
    maximumHeight: 211
    color: "transparent"

    Shortcut { enabled: !(panel.activeFocusItem && panel.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: panel.close() }

    EncodingsView {
        id: content
        anchors.fill: parent
        hostWindow: panel
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
