import QtQuick
import QtQuick.Effects
import Ambrosia

// Contact Sheet Captions options dialog, pixel-matched to macOS 27.3 Photos'
// IPXPrintCaptionOptions.nib (446×438 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 446
    implicitHeight: 438
    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: !matchNib
    property alias cardItem: card

    property string styleName: "Basic"
    property var styleOptions: ["Basic", "Classic", "Technical", "Minimal"]
    property bool showTitle: true
    property bool showCaptions: true
    property bool showDate: true
    property bool showKeywords: true
    property bool showFilename: true
    property bool showCamera: true
    property bool showShutter: true
    property bool showAperture: true
    property bool showFocal: true
    property bool showIso: true
    property bool showFlash: true
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#464545" : "#dfdfdf"
    readonly property color chkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkMark: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        onAccept = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 446
        height: 438
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Style: label (right-aligned at 177.5) + popup (x=183.5, y=24, w=120, h=24)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 28.5; width: 157.5; height: 16
            text: qsTr("Style:"); color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        }
        PopupButton {
            id: stylePop
            objectName: "photosCaptionStylePopup"
            anchors.left: parent.left; anchors.leftMargin: 183.5; y: 24; width: 120; height: 24; radius: 7
            dark: sheet.dark
            fillColor: sheet.ctrlFill
            pressedColor: sheet.ctrlPressed
            inkColor: sheet.btnInk
            accessibleLabel: qsTr("Style")
            items: [
                { text: qsTr("Basic"), value: "Basic" },
                { text: qsTr("Classic"), value: "Classic" },
                { text: qsTr("Technical"), value: "Technical" },
                { text: qsTr("Minimal"), value: "Minimal" }
            ]
            current: sheet.styleName
            onChosen: (v) => sheet.styleName = String(v || sheet.styleName)
        }

        // Contact sheet live preview card (x=20, y=64, w=406, h=197)
        Rectangle {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 20; y: 64; width: 406; height: 197; radius: 6
            color: sheet.dark ? "#161616" : "#ffffff"
            border.width: 1; border.color: sheet.dark ? "#333333" : "#d0d0d0"
            Text {
                anchors.centerIn: parent
                text: qsTr("%1 Contact Sheet Preview").arg(
                    sheet.styleName === "Classic" ? qsTr("Classic")
                    : sheet.styleName === "Technical" ? qsTr("Technical")
                    : sheet.styleName === "Minimal" ? qsTr("Minimal")
                    : qsTr("Basic"))
                color: sheet.dark ? "#9a9a9a" : "#666666"
                font.family: Theme.uiFont; font.pixelSize: 12
                font.variableAxes: ({ opsz: 12 })
                renderType: Text.NativeRendering
            }
        }

        // Left column checkboxes (x=74, y=269, 291, 313, 335, 357)
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 74; y: 269; width: 160; checked: sheet.showTitle; label: qsTr("Title"); onToggled: sheet.showTitle = !sheet.showTitle }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 74; y: 291; width: 160; checked: sheet.showCaptions; label: qsTr("Captions"); onToggled: sheet.showCaptions = !sheet.showCaptions }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 74; y: 313; width: 160; checked: sheet.showDate; label: qsTr("Date"); onToggled: sheet.showDate = !sheet.showDate }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 74; y: 335; width: 160; checked: sheet.showKeywords; label: qsTr("Keywords"); onToggled: sheet.showKeywords = !sheet.showKeywords }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 74; y: 357; width: 160; checked: sheet.showFilename; label: qsTr("Filename"); onToggled: sheet.showFilename = !sheet.showFilename }

        // Right column checkboxes (x=263, y=269, 291, 313, 335, 357, 379)
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 263; y: 269; width: 165; checked: sheet.showCamera; label: qsTr("Camera"); onToggled: sheet.showCamera = !sheet.showCamera }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 263; y: 291; width: 165; checked: sheet.showShutter; label: qsTr("Shutter Speed"); onToggled: sheet.showShutter = !sheet.showShutter }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 263; y: 313; width: 165; checked: sheet.showAperture; label: qsTr("Aperture"); onToggled: sheet.showAperture = !sheet.showAperture }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 263; y: 335; width: 165; checked: sheet.showFocal; label: qsTr("Focal Length"); onToggled: sheet.showFocal = !sheet.showFocal }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 263; y: 357; width: 165; checked: sheet.showIso; label: qsTr("ISO"); onToggled: sheet.showIso = !sheet.showIso }
        ChkRow { anchors.left: parent.left; anchors.leftMargin: 263; y: 379; width: 165; checked: sheet.showFlash; label: qsTr("Flash"); onToggled: sheet.showFlash = !sheet.showFlash }

        // Cancel (282, 406, 66×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 282; y: 406; width: 66; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK (360, 406, 66×24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 360; y: 406; width: 66; height: 24; radius: 7
            color: okA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
            MouseArea {
                id: okA; anchors.fill: parent
                onClicked: {
                    const cb = sheet.onAccept;
                    const cfg = { style: sheet.styleName, title: sheet.showTitle, captions: sheet.showCaptions, date: sheet.showDate, keywords: sheet.showKeywords, filename: sheet.showFilename, camera: sheet.showCamera, shutter: sheet.showShutter, aperture: sheet.showAperture, focal: sheet.showFocal, iso: sheet.showIso, flash: sheet.showFlash };
                    sheet.dismiss();
                    if (cb) cb(cfg);
                }
            }
        }
    }

    component ChkRow: Item {
        id: cr
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            anchors.left: parent.left; width: 16; height: 16; radius: 4.5
            color: cr.checked ? sheet.chkOnFill : sheet.chkOffFill
            Canvas {
                anchors.fill: parent; visible: cr.checked
                property color ink: sheet.chkMark
                onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                }
            }
        }
        Text { anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16; text: cr.label; color: sheet.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; onClicked: cr.toggled() }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: stylePop.menuOpen
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (!stylePop.menuOpen) dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && !stylePop.menuOpen
        onActivated: sheet.dismiss()
    }

}
