import QtQuick
import QtQuick.Effects
import Ambrosia

// Library Upgrade Confirmation view, pixel-matched to macOS 27.3 Photos'
// IPXLibraryUpgradeConfirmViewController.nib (894×577 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 894
    implicitHeight: 577
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string titleText: qsTr("Upgrade Library")
    property string detailText: qsTr("This library needs to be upgraded for this version of Photos.")
    property string alternateLabel: qsTr("Choose Library")
    property string confirmLabel: qsTr("Upgrade")
    property var onAlternate: null
    property var onConfirm: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#464545" : "#dfdfdf"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(title, detail, altText, confText, cbAlt, cbConf) {
        titleText = title || qsTr("Upgrade Library");
        detailText = detail || qsTr("This library needs to be upgraded for this version of Photos.");
        alternateLabel = altText || qsTr("Cancel");
        confirmLabel = confText || qsTr("Upgrade");
        onAlternate = cbAlt || null;
        onConfirm = cbConf || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onAlternate = null;
        onConfirm = null;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    Rectangle {
        id: card
        width: 894
        height: 577
        anchors.centerIn: parent
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 24pt centered Title (x=250, y=238, w=394, h=28)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 250; y: 238; width: 394; height: 28
            text: sheet.matchNib ? "Title" : sheet.titleText
            textFormat: Text.PlainText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 24
            font.variableAxes: ({ opsz: 24 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        // 13pt centered Detail Text (x=250, y=278, w=394, h=16)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 250; y: 278; width: 394; height: 16
            text: sheet.matchNib ? "Detail Text" : sheet.detailText
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        // AlternateButton (x=321, y=315.5, w=120, h=24, radius=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 321; y: 315.5; width: 120; height: 24; radius: 7
            color: altA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: sheet.matchNib ? "AlternateButton" : sheet.alternateLabel; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: altA; anchors.fill: parent
                onClicked: { const cb = sheet.onAlternate; sheet.dismiss(); if (cb) cb(); }
            }
        }

        // ConfirmButton (x=453, y=315.5, w=120, h=24, radius=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 453; y: 315.5; width: 120; height: 24; radius: 7
            color: confA.pressed
                ? (sheet.activeControls ? "#0066dc" : sheet.ctrlPressed)
                : (sheet.activeControls ? "#017aff" : sheet.ctrlFill)
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: sheet.matchNib ? "ConfirmButton" : sheet.confirmLabel; color: sheet.activeControls ? "#ffffff" : sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: confA; anchors.fill: parent
                onClicked: { const cb = sheet.onConfirm; sheet.dismiss(); if (cb) cb(); }
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
