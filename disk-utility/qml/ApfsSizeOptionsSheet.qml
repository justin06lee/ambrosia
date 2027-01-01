import QtQuick
import QtQuick.Effects
import Ambrosia

// APFS Volume Size Options sub-sheet, pixel-matched to macOS 27.3 Golden Gate
// Disk Utility (342×240 pt).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showFocusRing: false
    property alias cardItem: card

    property string reserveSize: ""
    property string reserveUnit: "MB"
    property string quotaSize: ""
    property string quotaUnit: "MB"
    property var unitOptions: ["KB", "MB", "GB", "TB"]
    property var onDone: null

    readonly property color ground: dark ? "#2c2a28" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3f3d3b" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4a48" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: dark ? "#403e3d" : "#e0e0e0"
    readonly property color focusRing: Theme.accentName === "blue" ? (dark ? "#296e9c" : "#97b7fb") : Qt.alpha(Theme.accent.bg, dark ? 0.55 : 0.42)
    readonly property color focusInnerRim: Theme.accentName === "blue" ? (dark ? "#3073a1" : "#8daef2") : Qt.alpha(Theme.accent.bg, dark ? 0.72 : 0.60)
    readonly property color placeholderInk: dark ? "#a1a1a1" : "#8b8b8b"
    readonly property color primaryFill: (activeControls && !matchNib) ? Theme.accent.bg : ctrlFill
    readonly property color primaryInk: (activeControls && !matchNib) ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#262626"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(r, ru, q, qu, cb) {
        reserveSize = r || "";
        reserveUnit = ru || "MB";
        quotaSize = q || "";
        quotaUnit = qu || "MB";
        onDone = cb || null;
        visible = true;
        reserveInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        onDone = null;
    }

    function accept() {
        const cb = onDone;
        visible = false;
        onDone = null;
        if (cb) cb(reserveSize.trim(), reserveUnit, quotaSize.trim(), quotaUnit);
    }

    anchors.fill: parent
    visible: false
    z: 50

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        visible: !sheet.matchNib
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 342
        height: 240
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: (!sheet.matchNib && sheet.dark) ? 1 : 0
        border.color: "#464342"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Title ("Size Options", 20, 20.5, 302×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 302
            height: 16
            text: qsTr("Size Options")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Description (20, 44.5, 312×56 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 44.5
            width: 312
            text: qsTr("APFS volumes share storage space within their container. The optional reserve size ensures that amount of storage will remain available for this volume. The optional quota size limits how much storage this volume can allocate.")
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
        }

        // Reserve Size: row (y = 120).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 52
            y: 124.5
            width: 85.5
            height: 16
            text: qsTr("Reserve Size:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: 146
            y: 120
            width: 64
            height: 24

            Rectangle {
                visible: reserveInput.activeFocus || sheet.showFocusRing
                anchors.fill: parent
                anchors.margins: -3
                radius: 9
                color: "transparent"
                border.width: 3.5
                border.color: sheet.focusRing
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: 7
                color: sheet.fieldFill
                border.width: 1
                border.color: (reserveInput.activeFocus || sheet.showFocusRing) ? sheet.focusInnerRim : sheet.fieldRim

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    y: 0.5
                    height: parent.height
                    visible: reserveInput.text === ""
                    text: qsTr("None")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Normal
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    color: sheet.placeholderInk
                    verticalAlignment: Text.AlignVCenter
                }

                TextInput {
                    id: reserveInput
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    verticalAlignment: TextInput.AlignVCenter
                    text: sheet.reserveSize
                    onTextEdited: sheet.reserveSize = text
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Normal
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    color: sheet.labelInk
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.dark ? "#ffffff" : "#000000"
                    selectByMouse: true
                    cursorVisible: activeFocus && !sheet.showFocusRing && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.accept(); }
                }
            }
        }

        PopupButton {
            id: resUnitPop
            objectName: "duApfsReserveUnitPopup"
            anchors.left: parent.left
            anchors.leftMargin: 218
            y: 120
            width: 67.5
            height: 24
            radius: 6
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Reserve size unit")
            items: sheet.unitOptions
            current: sheet.reserveUnit
            onChosen: (v) => sheet.reserveUnit = String(v || sheet.reserveUnit)
        }

        // Quota Size: row (y = 152).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 52
            y: 156.5
            width: 85.5
            height: 16
            text: qsTr("Quota Size:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: 146
            y: 152
            width: 64
            height: 24

            Rectangle {
                visible: quotaInput.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 9
                color: "transparent"
                border.width: 3
                border.color: sheet.focusRing
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: 7
                color: sheet.fieldFill
                border.width: 1
                border.color: quotaInput.activeFocus ? sheet.focusInnerRim : sheet.fieldRim

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    y: 0.5
                    height: parent.height
                    visible: quotaInput.text === ""
                    text: qsTr("None")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Normal
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    color: sheet.placeholderInk
                    verticalAlignment: Text.AlignVCenter
                }

                TextInput {
                    id: quotaInput
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    verticalAlignment: TextInput.AlignVCenter
                    text: sheet.quotaSize
                    onTextEdited: sheet.quotaSize = text
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Normal
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                    color: sheet.labelInk
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.dark ? "#ffffff" : "#000000"
                    selectByMouse: true
                    cursorVisible: activeFocus && selectedText.length === 0
                    clip: true
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.accept(); }
                }
            }
        }

        PopupButton {
            id: quoUnitPop
            objectName: "duApfsQuotaUnitPopup"
            anchors.left: parent.left
            anchors.leftMargin: 218
            y: 152
            width: 67.5
            height: 24
            radius: 6
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Quota size unit")
            items: sheet.unitOptions
            current: sheet.quotaUnit
            onChosen: (v) => sheet.quotaUnit = String(v || sheet.quotaUnit)
        }

        // OK primary button (252, 196, 70×24 pt, radius 6.5).
        Rectangle {
            objectName: "okBtn"
            anchors.left: parent.left
            anchors.leftMargin: 252
            y: 196
            width: 70
            height: 24
            radius: 6.5
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("OK")
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            border.width: activeFocus ? 2 : 0
            border.color: sheet.focusRing
            Keys.onSpacePressed: (ev) => { ev.accepted = true; sheet.accept(); }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.accept(); }
            Keys.onEnterPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; sheet.accept(); }

            Text {
                anchors.centerIn: parent
                text: qsTr("OK")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && !sheet.matchNib) ? Font.Medium : Font.Normal
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                color: sheet.primaryInk
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.accept()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!resUnitPop.menuOpen && !quoUnitPop.menuOpen) sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !resUnitPop.menuOpen && !quoUnitPop.menuOpen
        onActivated: sheet.dismiss()
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: resUnitPop.menuOpen || quoUnitPop.menuOpen
        target: card
    }
}
