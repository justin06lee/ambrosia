import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Import Notes Error Log sheet, pixel-matched to macOS 27.3 Notes'
// ICMImportNotesErrorLogViewController.nib (526×178 pt collapsed, expands with log).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string headingText: qsTr("Some files weren't imported.")
    property string bodyText: qsTr("One file uses an unsupported format and can't be imported into Notes.")
    property string logText: ""
    property bool detailsOpen: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dadada"
    readonly property color primaryFill: (activeControls && !matchNib) ? "#017aff" : ctrlFill
    readonly property color primaryInk: (activeControls && !matchNib) ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color chevronInk: dark ? "#808080" : "#b5b5b5"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#414040" : "#eaeaea"

    function open(msg, log) {
        if (msg) bodyText = msg;
        logText = log || "";
        detailsOpen = false;
        visible = true;
    }

    function dismiss() { visible = false; }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+.", "Return", "Enter"]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 526
        height: sheet.detailsOpen ? 276 : 176
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3a3a3a" : "#e0e0e0")
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Yellow caution triangle icon (24, 16, 64×64 pt, hand-drawn).
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 24
            y: 16
            width: 64
            height: 64
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.lineJoin = "round";
                // White outer rim
                ctx.fillStyle = "#f2f2f2";
                ctx.beginPath();
                ctx.moveTo(32, 6);
                ctx.lineTo(59, 53);
                ctx.quadraticCurveTo(61, 57, 56, 57);
                ctx.lineTo(8, 57);
                ctx.quadraticCurveTo(3, 57, 5, 53);
                ctx.closePath();
                ctx.fill();
                // Yellow gradient triangle
                const g = ctx.createLinearGradient(0, 10, 0, 54);
                g.addColorStop(0, "#ffe01b");
                g.addColorStop(1, "#e5b200");
                ctx.fillStyle = g;
                ctx.beginPath();
                ctx.moveTo(32, 10);
                ctx.lineTo(55.5, 51.5);
                ctx.quadraticCurveTo(57, 54, 53.5, 54);
                ctx.lineTo(10.5, 54);
                ctx.quadraticCurveTo(7, 54, 8.5, 51.5);
                ctx.closePath();
                ctx.fill();
                // White exclamation bar & dot
                ctx.fillStyle = "#ffffff";
                ctx.beginPath();
                ctx.roundedRect(29.8, 22, 4.4, 18, 2.2, 2.2);
                ctx.fill();
                ctx.beginPath();
                ctx.arc(32, 46, 2.5, 0, Math.PI * 2);
                ctx.fill();
            }
        }

        // Heading ("Some files weren't imported.", 106, 17.5, 398×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 17.5
            width: 398
            height: 16
            text: sheet.headingText
            textFormat: Text.PlainText
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Subtitle (106, 42.5, 400×32 pt, 12pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 42.5
            width: 400
            text: sheet.bodyText
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 12 })
            color: sheet.labelInk
        }

        // More Info disclosure toggle (106, 78).
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 78
            width: 120
            height: 16

            Canvas {
                anchors.left: parent.left
                y: 1.5
                width: 13
                height: 13
                transform: Scale {
                    origin.x: 6.5
                    xScale: (!sheet.detailsOpen && Theme.isRtl) ? -1 : 1
                }
                property color ink: sheet.chevronInk
                property bool open: sheet.detailsOpen
                onInkChanged: requestPaint()
                onOpenChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    if (open) {
                        ctx.moveTo(3.0, 4.8); ctx.lineTo(6.5, 8.3); ctx.lineTo(10.0, 4.8);
                    } else {
                        ctx.moveTo(5.0, 3.0); ctx.lineTo(8.5, 6.5); ctx.lineTo(5.0, 10.0);
                    }
                    ctx.stroke();
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 17
                y: 0.5
                height: 16
                text: qsTr("More Info")
                textFormat: Text.PlainText
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.labelInk
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.detailsOpen = !sheet.detailsOpen
            }
        }

        // Error log text box (106, 102, 400×20 collapsed, 400×120 expanded).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 106
            y: 102
            width: 400
            height: sheet.detailsOpen ? 120 : 20
            color: sheet.boxFill
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            Flickable {
                anchors.fill: parent
                anchors.margins: 4
                contentWidth: width
                contentHeight: logEdit.implicitHeight
                clip: true

                TextEdit {
                    id: logEdit
                    width: parent.width
                    readOnly: true
                    selectByMouse: true
                    wrapMode: TextEdit.Wrap
                    text: sheet.logText
                    textFormat: TextEdit.PlainText
                    renderType: Text.NativeRendering
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ "opsz": 11 })
                    color: sheet.labelInk
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.labelInk
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; impErrMenu.open(); }
                    }
                    Platform.Menu {
                        id: impErrMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Copy"); enabled: logEdit.selectedText.length > 0; onTriggered: logEdit.copy() }
                        Platform.MenuItem { text: qsTr("Select All"); enabled: logEdit.text.length > 0; onTriggered: logEdit.selectAll() }
                    }
                }
            }
        }

        // OK primary button (416, height - 44, 90×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 416
            y: parent.height - 44
            width: 90
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                textFormat: Text.PlainText
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && !sheet.matchNib) ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.primaryInk
            }
            MouseArea { id: okArea; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
    }

    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
