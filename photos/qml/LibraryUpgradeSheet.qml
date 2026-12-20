import QtQuick
import QtQuick.Effects
import Ambrosia

// Library Upgrade Confirmation view, pixel-matched to macOS 27.3 Photos'
// IPXLibraryUpgradeConfirmViewController.nib (894×577 pt).
Item {
    id: sheet

    implicitWidth: 894
    implicitHeight: 577
    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string titleText: "Upgrade Library"
    property string detailText: "This library needs to be upgraded for this version of Photos."
    property string alternateLabel: "Choose Library"
    property string confirmLabel: "Upgrade"
    property var onAlternate: null
    property var onConfirm: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color headingInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    function open(title, detail, altText, confText, cbAlt, cbConf) {
        titleText = title || "Upgrade Library";
        detailText = detail || "This library needs to be upgraded for this version of Photos.";
        alternateLabel = altText || "Cancel";
        confirmLabel = confText || "Upgrade";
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
        color: Theme.dark ? "#66000000" : "#33000000"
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
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 24pt centered Title (x=250, y=237.5, w=394, h=28)
        Text {
            x: 250; y: 237.5; width: 394; height: 28
            text: sheet.titleText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 24
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        // 13pt centered Detail Text (x=250, y=277.5, w=394, h=16)
        Text {
            x: 250; y: 277.5; width: 394; height: 16
            text: sheet.detailText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        // AlternateButton (x=321, y=315.5, w=120, h=24, radius=6)
        Rectangle {
            x: 321; y: 315.5; width: 120; height: 24; radius: 6
            color: altA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: sheet.alternateLabel; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea {
                id: altA; anchors.fill: parent
                onClicked: { const cb = sheet.onAlternate; sheet.dismiss(); if (cb) cb(); }
            }
        }

        // ConfirmButton (x=453, y=315.5, w=120, h=24, radius=6, accent blue)
        Rectangle {
            x: 453; y: 315.5; width: 120; height: 24; radius: 6
            color: confA.pressed ? "#0064d2" : "#017aff"
            Text { anchors.centerIn: parent; text: sheet.confirmLabel; color: "#ffffff"; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea {
                id: confA; anchors.fill: parent
                onClicked: { const cb = sheet.onConfirm; sheet.dismiss(); if (cb) cb(); }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
