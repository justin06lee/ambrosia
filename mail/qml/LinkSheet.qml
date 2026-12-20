import QtQuick
import QtQuick.Effects
import Ambrosia
import Mail

// Edit ▸ Add Link… (⌘K), pixel-matched to macOS 27.3 Mail's HyperlinkPanel.nib
// (365×152 pt sheet: instruction label, 327×47 URL text box, Remove Link,
// Cancel, and OK buttons).
Item {
    id: sheet

    property bool activeControls: true
    property bool matchNib: false
    property bool canRemove: false
    property alias cardItem: card
    signal applied(string url)
    signal removed()

    readonly property bool canConfirm: urlInput.text.trim().length > 0
    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#3b3a3a" : "#efefef")
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color disabledInk: Theme.dark ? "#6f6e6e" : "#9a9a9a"

    function open(initialUrl, hasExistingLink) {
        urlInput.text = initialUrl || "";
        canRemove = !!hasExistingLink;
        visible = true;
        urlInput.forceActiveFocus();
        urlInput.selectAll();
    }

    function dismiss() {
        visible = false;
    }

    function submit() {
        const trimmed = urlInput.text.trim();
        if (trimmed === "") return;
        visible = false;
        applied(trimmed);
    }

    anchors.fill: parent
    visible: false
    z: 50

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: sheet.matchNib ? undefined : parent
        x: 0; y: 0
        width: 365
        height: 152
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Instruction label (x=20, y=20.5, 13 pt Regular)
        Text {
            x: 20; y: 20.5
            width: 325
            text: "Enter the Internet address (URL) for this link."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Multi-line URL field (x=19, y=43, w=327, h=47, r=7.5)
        Rectangle {
            x: 19; y: 43; width: 327; height: 47; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: urlInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextEdit {
                id: urlInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                anchors.topMargin: 5
                anchors.bottomMargin: 5
                wrapMode: TextEdit.WrapAnywhere
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: sheet.ink
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: (ev) => { ev.accepted = true; sheet.submit(); }
                Keys.onEnterPressed: (ev) => { ev.accepted = true; sheet.submit(); }
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Remove Link button (x=20, y=108, w=101, h=24, r=6.5)
        Rectangle {
            x: 20; y: 108; width: 101; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canRemove ? sheet.btnDisabled
                : remMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Remove Link"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canRemove ? sheet.bodyInk : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: remMa
                anchors.fill: parent
                enabled: sheet.canRemove
                onClicked: {
                    sheet.visible = false;
                    sheet.removed();
                }
            }
        }

        // Cancel button (x=189, y=108, w=72, h=24, r=6.5)
        Rectangle {
            x: 189; y: 108; width: 72; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=273, y=108, w=72, h=24, r=6.5)
        Rectangle {
            x: 273; y: 108; width: 72; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canConfirm ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && sheet.canConfirm) ? 500 : 400
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canConfirm ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canConfirm
                onClicked: sheet.submit()
            }
        }
    }
}
