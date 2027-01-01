import QtQuick
import QtQuick.Effects
import Ambrosia

// Music Error Report sheet, pixel-matched to macOS 27.3 Music's
// ErrorReportDialog.nib (460×348 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 460
    implicitHeight: 348

    property string mainText: qsTr("Some tracks could not be imported.")
    property string otherText: qsTr("See the list below for details.")
    property bool doNotWarnAgain: false
    property string summaryText: qsTr("total errors")
    property bool expanded: true
    property var errors: []
    property var onSave: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color chkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#dadada" : "#515151"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(main, other, list) {
        mainText = main || qsTr("Some items could not be processed.");
        otherText = other || "";
        errors = list || [];
        summaryText = errors.length === 1 ? qsTr("1 error") : qsTr("%1 errors").arg(errors.length);
        doNotWarnAgain = false;
        expanded = true;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    anchors.fill: parent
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
        width: 460
        height: sheet.expanded ? 348 : 184
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3f3d3d" : "#e5e5e5"
        clip: true

        // Main text (x=92, y=20, w=348, h=16)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 92; y: 20.5; width: 348; height: 16
            text: sheet.mainText
            textFormat: Text.PlainText
            color: sheet.matchNib ? sheet.mutedInk : sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Other text (x=92, y=51, w=348, h=14)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 92; y: 51.0; width: 348; height: 14
            text: sheet.otherText
            textFormat: Text.PlainText
            color: sheet.matchNib ? sheet.mutedInk : sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // "Do not warn me again" checkbox (x=92, y=80, 16×16)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 92; y: 80; width: 348; height: 16
            Rectangle {
                anchors.left: parent.left; width: 16; height: 16; radius: 4.5
                color: sheet.doNotWarnAgain ? (sheet.dark ? "#067eff" : "#0078f9") : sheet.chkOffFill
                Canvas {
                    anchors.fill: parent; visible: sheet.doNotWarnAgain
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = "#ffffff"; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16; text: qsTr("Do not warn me again")
                color: sheet.chkInk; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.doNotWarnAgain = !sheet.doNotWarnAgain }
        }

        // Disclosure chevron (x=20, y=105.5, 13×13) + total errors label (x=53, y=104)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 104; width: 420; height: 16
            Canvas {
                anchors.left: parent.left; y: 1.5; width: 13; height: 13
                transform: Scale { origin.x: 6.5; xScale: Theme.isRtl ? -1 : 1 }
                property bool open: !sheet.matchNib && sheet.expanded
                property color ink: sheet.dark ? "#808080" : "#bfbfbf"
                onOpenChanged: requestPaint(); onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    if (open) { c.moveTo(3.0, 4.5); c.lineTo(6.5, 8.2); c.lineTo(10.0, 4.5); }
                    else { c.moveTo(4.8, 3.0); c.lineTo(8.5, 6.5); c.lineTo(4.8, 10.0); }
                    c.stroke();
                }
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 33; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16; text: sheet.summaryText; textFormat: Text.PlainText
                color: sheet.mutedInk; font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.expanded = !sheet.expanded }
        }

        // Scrollable error table (x=20, y=124, w=420, h=160)
        Rectangle {
            visible: sheet.expanded
            anchors.left: parent.left; anchors.leftMargin: 20; y: 124; width: 420; height: 160
            color: sheet.tableFill; border.width: 1; border.color: sheet.tableBorder; clip: true
            ListView {
                anchors.fill: parent; anchors.margins: 1; clip: true
                model: sheet.errors
                delegate: Text {
                    required property string modelData
                    width: ListView.view.width - 16; anchors.left: parent.left; anchors.leftMargin: 8; height: 20
                    text: modelData; textFormat: Text.PlainText; color: sheet.labelInk
                    font.family: Theme.uiFont; font.pixelSize: 11
                    font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
                }
            }
        }

        // Save (x=20, y=height-44, w=53.5, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: parent.height - 44; width: 53.5; height: 24; radius: 7
            color: saveA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Save"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: saveA; anchors.fill: parent; onClicked: { if (sheet.onSave) sheet.onSave(); } }
        }

        // Cancel (x=288, y=height-44, w=70, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 288; y: parent.height - 44; width: 70; height: 24; radius: 7
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK (x=370, y=height-44, w=70, h=24)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 370; y: parent.height - 44; width: 70; height: 24; radius: 7
            color: okA.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("OK"); color: sheet.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okA; anchors.fill: parent; onClicked: sheet.dismiss() }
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
